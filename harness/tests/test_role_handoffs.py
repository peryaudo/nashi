# SPDX-License-Identifier: Apache-2.0
import importlib.util
import json
import re
import shutil
import subprocess
import runpy
import sys
import tempfile
import unittest
from importlib.machinery import SourceFileLoader
from pathlib import Path
from unittest.mock import patch

from flow_steps import Steps
import check_details
import flow_common
from flow_common import canonical, compact, digest
from holdout_names import HoldoutNames

sys.path.append(str(Path(__file__).resolve().parents[1]))
from hang_limit import HANG_LIMIT

FINDING = "Missing case: naïve input\nOnly the oracle can settle it."
REFUSAL = "The pinned oracle cannot run this API.\nThe memo already records the gap."
DISPUTE = "The new goldens still omit the callback result."
NEXT = "A new finding about memo coverage."
SECOND = "Added the missing coverage note."
REVIEW = dict(file="Sources/Demo.swift", line=12, problem="Wrong state after callback",
              mustFix=True, where="code")
PROBE_REVIEW = dict(file="docs/spec/Foundation/Demo.md", problem=FINDING,
                    mustFix=True, where="probe")


class HandoffSteps(Steps):
    def __init__(self, implementers, authors, reviews, lands):
        super().__init__(Path(__file__).resolve().parents[1] / "flows/fix.py")
        self.answers = {
            "nashi-implementer": iter(implementers),
            "nashi-probe-author": iter(authors),
            "nashi-reviewer": iter(reviews + [{"findings": []}]),
        }
        self.findings = []
        self.held = []
        self.lands = iter(lands)

    def agent(self, role, prompt, phase, label, schema=None, *, validate=None, fresh_task=None, sealed=False):
        answer = super().agent(role, prompt, phase, label, schema, fresh_task=fresh_task)
        if problem := validate(answer):
            raise AssertionError(f"{role}: {problem}")
        return answer

    def answer(self, role, prompt):
        answer = next(self.answers[role])
        if role == "nashi-reviewer":
            self.findings = answer.get("findings", [])
        return answer

    def command(self, directory, command):
        if command.startswith("../../harness/findings-holdout "):
            expected = digest(canonical(self.findings))
            if command.split()[-1] != expected:
                raise AssertionError(command)
            return dict(exit=0, json=json.dumps(dict(count=len(self.findings), digest=expected, holdout=self.held)))
        if command == "../../harness/carrier-areas":
            return dict(exit=0, json=json.dumps(dict(sources=False, listed=[])))
        if command.startswith("harness/land ") and (report := next(self.lands, None)):
            return dict(exit=1, json=json.dumps(report), tail="")
        return super().command(directory, command)


class DifferingSteps(HandoffSteps):
    """A merged landing whose build named a unit with another interface than recorded."""

    def __init__(self):
        super().__init__([work()], [], [], [])

    def command(self, directory, command):
        if command.startswith("harness/land "):
            return dict(exit=0, json=json.dumps(dict(status="merged", commit="abc", interface_differences=["UIKit"])), tail="")
        return super().command(directory, command)


class InterfaceDifferences(unittest.TestCase):
    def test_the_planner_hears_of_a_unit_whose_interface_differed(self):
        run = DifferingSteps().run(dict(id="Foundation/Demo", kind="fix", milestone=4, goal="Demo"))
        self.assertEqual(run["result"]["status"], "landed", run["result"])
        self.assertEqual(run["result"]["forPlanner"],
                         dict(item="Foundation/Demo", interfaceDifferences=["UIKit"]))


class LandingSteps(HandoffSteps):
    """A landing that fails on `units`, all of them the item's."""

    def __init__(self, implementers, authors, reviews, lands, units):
        super().__init__(implementers, authors, reviews, lands)
        self.units = units

    def command(self, directory, command):
        if command.startswith("../../harness/check-signature "):
            reply = json.dumps(dict(units=self.units))
        elif command.startswith("NASHI_CHECK_OUTPUT="):
            reply = json.dumps(dict(item=self.units, main=[], varying=[]))
        else:
            return super().command(directory, command)
        return dict(exit=0, json=reply, output=reply, tail=reply)

    def keep_signature(self, judge, step):
        pass

    def landing_holdouts(self, directory, judge):
        return {}

    def patch_id(self, directory):
        # Every implementer step commits a repair.
        return str(sum(e["type"] == "nashi-implementer" for e in self.events))

    def step_output(self, judge):
        return Path(judge)

    def repair_units(self, units):
        return compact(units)


OVERFIT_AREA = "Foundation/Demo"
# A holdout probe of the scratch repository, joined so that this file quotes no holdout path.
SEALED = "/".join(["conformance", "holdout", OVERFIT_AREA, "a_sealed_case.swift"])
OVERFIT_UNIT = [f"tools/conform --changed Foundation --area {OVERFIT_AREA}", OVERFIT_AREA]
BUILD_UNIT = ["tools/build --build-tests", "build failed"]
FAILED_LANDING = {"status": "check-failed", "output": "check.out"}


class OverfitSteps(LandingSteps):
    """Landings that fail the overfit rule. `added` is what each repair of the probe author committed."""

    def __init__(self, added, *, others=(), authors=None, flow="fix"):
        super().__init__([work()] + [work()] * len(added),
                         authors or [work(f"SECRET-{i}", areas=[OVERFIT_AREA], open=[f"SECRET-open-{i}"],
                                          probeFindings=[f"SECRET-finding-{i}"]) for i in range(len(added))],
                         [{"findings": []}] * 8, [FAILED_LANDING] * len(added), [OVERFIT_UNIT, *others])
        self.added = iter(added)
        if flow == "area":
            self.path = self.path.with_name("area.py")
            self.answers["nashi-spec-author"] = iter(["done"])
            self.answers["nashi-probe-author"] = iter([work(areas=[OVERFIT_AREA]), *self.answers["nashi-probe-author"]])

    def landing_overfits(self, judge):
        return {tuple(OVERFIT_UNIT)}

    def overfit_repair(self, directory, before, areas):
        return next(self.added)


class OverfitLanding(unittest.TestCase):
    def run_flow(self, added, kind="fix", **fields):
        self.steps = OverfitSteps(added, flow=kind, **fields)
        run = self.steps.run(dict(id=OVERFIT_AREA, kind=kind, milestone=4, goal="Demo"))
        self.result = run["result"]
        self.events = run["events"]

    def tasks(self, role):
        return [event["prompt"] for event in self.events if event["type"] == "nashi-" + role]

    def test_the_probe_author_repairs_it_and_the_implementer_follows_the_new_goldens(self):
        for kind in ("fix", "area"):
            with self.subTest(kind=kind):
                self.run_flow([["Foundation/Demo/added"]], kind)
                self.assertEqual(self.result["status"], "landed", self.result)
                steps = [event["type"] if event["type"] != "nashi-runner" else event["command"].split()[0]
                         for event in self.events]
                landing = steps.index("harness/land")
                after = [step for step in steps[landing + 1:]
                         if step.startswith("nashi-") or step in ("harness/oracle-request", "harness/land",
                                                                  "../../harness/commit-goldens")]
                self.assertEqual(after, ["nashi-probe-author", "harness/oracle-request",
                                         "../../harness/commit-goldens", "nashi-implementer", "nashi-reviewer",
                                         "harness/land"])
                author, repair = self.tasks("probe-author")[-1], self.tasks("implementer")[-1]
                self.assertIn(f"failed the overfit rule of PROMPT.md §7.4 for {OVERFIT_AREA}. Compare", author)
                self.assertIn("at most 15,", author)
                self.assertIn("also where it is closed", author)
                self.assertIn(f"new public probes of {OVERFIT_AREA}", repair)
                # Neither the failed unit's list nor a word of the author's answer.
                self.assertNotIn(OVERFIT_UNIT[0], repair)
                for role in ("implementer", "reviewer"):
                    for task in self.tasks(role):
                        self.assertNotIn("SECRET", task)
                self.assertNotIn("SECRET", json.dumps(self.result))

    def test_a_holdout_ratchet_of_the_same_area_may_be_covered_by_the_overfit_probes(self):
        steps = OverfitRatchetSteps()
        run = steps.run(dict(id=OVERFIT_AREA, kind="fix", milestone=4, goal="Demo"))
        self.events = run["events"]
        self.assertEqual(run["result"]["status"], "landed", run["result"])
        authors = [i for i, event in enumerate(self.events) if event["type"] == "nashi-probe-author"]
        self.assertEqual(len(authors), 2)
        between = [event.get("command", "").split(" ")[0] for event in self.events[authors[0]:authors[1]]]
        self.assertIn("../../harness/commit-goldens", between)
        self.assertIn("in coveringProbes", self.events[authors[1]]["prompt"])
        repair = self.tasks("implementer")[-1]
        self.assertIn(f"public probe {steps.probe} returned FAIL", repair)

    def test_other_failures_of_the_landing_still_go_to_the_implementer(self):
        self.run_flow([["Foundation/Demo/added"]], others=[BUILD_UNIT])
        self.assertEqual(self.result["status"], "landed", self.result)
        repair = self.tasks("implementer")[-1]
        self.assertIn(compact([BUILD_UNIT]), repair)
        self.assertNotIn(OVERFIT_UNIT[0], repair)
        self.assertEqual(len(self.tasks("probe-author")), 1)

    def test_fifteen_public_probes_bound_one_run(self):
        names = [f"Foundation/Demo/p{i}" for i in range(16)]
        self.run_flow([names[:10], names[10:15]])
        self.assertEqual(self.result["status"], "landed", self.result)
        self.assertIn("at most 5,", self.tasks("probe-author")[-1])
        for added, reason in (([names[:16]], "added more than 15 public probes"),
                              ([names[:10], names[10:16]], "added more than 5 public probes"),
                              ([names[:15], []], "returned after 15 public probes")):
            with self.subTest(reason=reason):
                self.run_flow(added)
                self.assertEqual(self.result["status"], "stuck", self.result)
                self.assertIn(reason, self.result["reason"])
                self.assertIn(OVERFIT_AREA, self.result["reason"])

    def test_a_repair_without_usable_probes_ends_for_the_planner_without_the_authors_words(self):
        for added, fields, reason in (
                ([[]], {}, "found no public probe to add"),
                ([None], {}, "change more than new public probes"),
                ([["Foundation/Demo/added"]], dict(authors=[work("SECRET", unmet="SECRET-unmet", areas=[])]),
                 "could not add public probes")):
            with self.subTest(reason=reason):
                self.run_flow(added, **fields)
                self.assertEqual(self.result["status"], "stuck", self.result)
                self.assertIn(f"{reason}", self.result["reason"])
                self.assertIn(OVERFIT_AREA, self.result["reason"])
                self.assertNotIn("SECRET", json.dumps(self.result))
                self.assertEqual(len(self.tasks("implementer")), 1)


class OverfitRatchetSteps(OverfitSteps):
    """One area fails the overfit rule and the holdout ratchet. The probe author covers the ratchet with
    the probe it has just added for the rates, which can be judged only once the oracle has recorded it."""
    probe = "Foundation/Demo/added"

    def __init__(self):
        super().__init__([[self.probe]], authors=[work(areas=[OVERFIT_AREA]),
                                                  work(areas=[], coveringProbes=[self.probe])])

    def landing_holdouts(self, directory, judge):
        return {(OVERFIT_UNIT[0], OVERFIT_AREA): ("conformance/holdout/.holdout-names-landing-x.txt", {b"x"})}

    def count(self, kind):
        return sum(event["type"] == kind for event in self.events)

    def branch_tip(self, directory):
        return str(self.count("nashi-probe-author"))

    def existing_public_probe(self, directory, before, probe):
        # The first probe-author call committed it.
        return probe == self.probe and int(before) >= 1

    def command(self, directory, command):
        if command == f"tools/conform --no-write --json --filter {self.probe}":
            recorded = any(event.get("command", "").startswith("../../harness/commit-goldens ")
                           for event in self.events)
            result = "NO_GOLDEN" if not recorded else "PASS" if self.count("nashi-implementer") > 1 else "FAIL"
            report = json.dumps(dict(mode="plain", ok=result == "PASS", probes=[dict(id=self.probe, result=result)]))
            return dict(exit=int(result != "PASS"), json=report, output=report, tail=report)
        return super().command(directory, command)


class OverfitDriver(unittest.TestCase):
    """What run-flow reads of the landing report and of the probe author's commits."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        harness = Path(__file__).resolve().parents[1]
        loader = SourceFileLoader("run_flow_overfit", str(harness / "run-flow"))
        self.module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
        with patch.object(sys, "dont_write_bytecode", True):
            loader.exec_module(self.module)
        self.module.ROOT = self.root
        self.driver = self.module.Driver("fix", OVERFIT_AREA)
        self.driver.run_dir = self.root / "run"
        self.driver.common = flow_common
        self.driver.check_details = check_details
        self.driver.holdout_names = HoldoutNames
        self.write("conformance/probes/Foundation/Demo/public.swift", "// public\n")
        self.write(SEALED, "// sealed\n")
        self.write("docs/spec/Foundation/Demo.md", "memo\n")
        self.git("init", "-q")
        self.commit("start")
        self.before = self.git("rev-parse", "HEAD").strip()

    def write(self, path, content):
        (self.root / path).parent.mkdir(parents=True, exist_ok=True)
        (self.root / path).write_text(content)

    def git(self, *args):
        return subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@example.com", *args], cwd=self.root,
                              check=True, capture_output=True, text=True, timeout=HANG_LIMIT).stdout

    def commit(self, message):
        self.git("add", "-A")
        self.git("commit", "-qm", message)

    def repair(self):
        return self.driver.overfit_repair(".", self.before, [OVERFIT_AREA])

    def test_new_public_probes_and_a_memo_change_are_counted(self):
        self.write("conformance/probes/Foundation/Demo/added.swift", "// added\n")
        self.write("docs/spec/Foundation/Demo.md", "memo\nA rule.\n")
        self.commit("Add a probe")
        self.assertEqual(self.repair(), ["Foundation/Demo/added"])

    def test_commits_that_touch_more_or_speak_of_the_other_set_are_refused(self):
        added = "conformance/probes/Foundation/Demo/added.swift"
        for name, path, content, message in (
                ("existing probe", "conformance/probes/Foundation/Demo/public.swift", "// changed\n", "Change"),
                ("other area", "conformance/probes/Foundation/Other/o.swift", "// o\n", "Add"),
                ("holdout probe", SEALED, "// changed\n", "Change"),
                ("golden", "conformance/goldens/Foundation/Demo/added.json", "{}\n", "Add"),
                ("message", added, "// added\n", "Copy the holdout"),
                ("comment", added, "// as in Holdout\n", "Add"),
                ("name", added, "// a_sealed_case\n", "Add")):
            with self.subTest(name):
                self.git("checkout", "-q", "-B", "case", self.before)
                self.write(path, content)
                self.commit(message)
                self.assertIsNone(self.repair())

    def test_overfit_lines_are_read_from_the_probe_runs_alone(self):
        report = self.driver.step_output("judge").with_suffix(".judge.out")
        report.parent.mkdir()
        command = OVERFIT_UNIT[0]
        line = "OVERFIT {}: the public and holdout pass rates differ by more than 10 points"
        report.write_text(f"$ {command}\n{line.format(OVERFIT_AREA)}\nmake check: FAILED (status 1): {command}\n"
                          f"$ tools/claudemd-check\n{line.format('Foundation/Other')}\n"
                          "make check: FAILED (status 1): tools/claudemd-check\n")
        self.assertEqual(self.driver.landing_overfits("judge"), {(command, OVERFIT_AREA)})


def work(summary="Committed.", **fields):
    return dict(summary=summary, **fields)


GAPS = "docs/known-gaps/Foundation/Demo.md"
GAP = "The callback result of Demo.run with empty input."
DISPUTED = f"answered probe finding raised again: {FINDING}\n{DISPUTE}\nProbe author's answer:\n{REFUSAL}"
MARKER = f"Disputed probe finding {digest(DISPUTED)}"


def classified(kind="probe-only", number=1, **fields):
    entry = dict(number=number, gaps=GAPS, gap=GAP, **{"class": kind})
    entry.update(fields)
    return {"disputes": [entry]}


class StaleConflictSteps(HandoffSteps):
    """An old branch whose rebase restores the goldens of another area."""

    def __init__(self):
        super().__init__([work(unmet="no type"), work(unmet="no type"), work()], [], [], [])
        self.areas = []

    def behind_main(self, directory):
        return True

    def record_start_rebase(self, before, after):
        pass

    def resolve_rebase(self, item, report):
        return {"Foundation/Other"}

    def command(self, directory, command):
        if command.startswith("harness/preland-lints --rebase-only "):
            reply = json.dumps(dict(status="conflict", pending=True, item="Foundation/Demo"))
            return dict(exit=1, json=reply, output=reply, tail=reply)
        if command.startswith("harness/oracle-request --area "):
            self.areas.append((command.split()[-1], sum(e["type"] == "nashi-implementer" for e in self.events)))
            return dict(exit=0, json='{"id":"job","results":"results"}', tail="")
        return super().command(directory, command)


class StaleBase(unittest.TestCase):
    def test_restored_goldens_are_recorded_before_the_question_on_main(self):
        steps = StaleConflictSteps()
        run = steps.run(dict(id="Foundation/Demo", kind="fix", milestone=4, goal="Demo"))
        self.assertEqual(run["result"]["status"], "landed", run["result"])
        # Two implementer answers preceded the request, and the question on main followed it.
        self.assertEqual(steps.areas, [("Foundation/Other", 2)])

    def test_long_unmet_keeps_the_moved_base_directions_in_both_tasks(self):
        unmet = "Missing results. " + "é" * 9000
        steps = StaleConflictSteps()
        steps.answers["nashi-implementer"] = iter([work(unmet=unmet), work(unmet=unmet), work()])
        run = steps.run(dict(id="Foundation/Demo", kind="fix", milestone=4, goal="Demo"))
        self.assertEqual(run["result"]["status"], "landed", run["result"])
        _, followup, turn = (event for event in run["events"] if event["type"] == "nashi-implementer")
        self.assertIn("Could a probe settle", followup["prompt"])
        for prompt in (turn["prompt"], turn["handoff"]):
            self.assertIn("Do what you can on this revision, commit, and return in unmet only what remains.", prompt)
            paths = re.findall(r"Read the complete points left open at (.+) using cat or sed -n\.", prompt)
            self.assertEqual(len(paths), 1)
            self.assertEqual(Path(paths[0]).read_text(encoding="utf-8"), unmet)
        steps._scratch.cleanup()


class StartConflictSteps(StaleConflictSteps):
    """A kept branch behind main; `rebases` are the Start rebase's reports in turn."""

    def __init__(self, implementers, rebases):
        super().__init__()
        self.answers["nashi-implementer"] = iter(implementers)
        self.rebases = iter(rebases)

    def kept_branch(self, slug):
        return True

    def command(self, directory, command):
        if command.startswith("harness/preland-lints --rebase-only "):
            status = next(self.rebases)
            report = dict(status=status, item="Foundation/Demo")
            if status == "conflict":
                report["pending"] = True
            elif status == "dirty":
                report.update(paths=["Sources/Demo.swift"], protected=False)
            reply = json.dumps(report)
            return dict(exit=0 if status == "clean" else 1, json=reply, output=reply, tail=reply)
        return super().command(directory, command)


class StartBase(unittest.TestCase):
    def assert_recorded_once_after_the_build(self, steps, implementers_before):
        run = steps.run(dict(id="Foundation/Demo", kind="fix", milestone=4, goal="Demo"))
        self.assertEqual(run["result"]["status"], "landed", run["result"])
        commands = [event.get("command", "") for event in run["events"]]
        build = commands.index("NASHI_BUILD_KIND=work make build")
        request, = [i for i, c in enumerate(commands) if c.startswith("harness/oracle-request ")]
        check, = [i for i, c in enumerate(commands) if c == "tools/conform --goldens"]
        self.assertLess(build, request)
        self.assertLess(request, check)
        self.assertEqual(steps.areas, [("Foundation/Other", implementers_before)])

    def test_start_conflict_leaves_the_restored_goldens_to_start(self):
        self.assert_recorded_once_after_the_build(StartConflictSteps([work()], ["conflict"]), 0)

    def test_a_rebase_inside_the_start_rebase_leaves_them_to_start_too(self):
        steps = StartConflictSteps([work(unmet="no type"), work(unmet="no type"), work(), work()],
                                   ["dirty", "conflict", "clean"])
        # The dirty repair's two answers and the question on main preceded the request.
        self.assert_recorded_once_after_the_build(steps, 3)


class GateSteps(HandoffSteps):
    """`written` is git grep's exit status for the gaps entry."""

    def __init__(self, classification, written=0, *, implementers=None, authors=None, names=()):
        super().__init__(
            implementers or [work(probeFindings=[FINDING]), work(raisedAgain=[1], raisedAgainReasons=[DISPUTE]), work()],
            authors or [work(REFUSAL)], [{"findings": []}, classification], [])
        self.written, self.names = written, names

    def names_holdout(self, directory, text):
        return any(name in text for name in self.names)

    def command(self, directory, command):
        if command.startswith("git grep "):
            return dict(exit=self.written, json="", tail="")
        return super().command(directory, command)


class ReturnedSteps(HandoffSteps):
    """Review findings that come back. `changing` gives each review another tree."""

    def __init__(self, reviews, *, implementers=(), authors=(), changing=False, counts=(3, 1)):
        super().__init__(list(implementers) or [work()] * 5, list(authors), list(reviews), [])
        self.changing, self.states, self.counts = changing, 0, counts

    def probe_counts(self, directory, item):
        return self.counts

    def review_state(self, directory):
        if self.changing:
            self.states += 1
        return self.states, "tree", "changes"

    def command(self, directory, command):
        if command.startswith("git grep "):
            # The line is there once the implementer was asked to write it.
            written = any("classified the disputes below" in event.get("prompt", "") for event in self.events)
            return dict(exit=0 if written else 1, json="", tail="")
        return super().command(directory, command)


class ReturnedFindings(unittest.TestCase):
    """PROMPT.md §7.6, "Bound of the review": a finding that comes back is classed once."""

    CODE = dict(REVIEW, problem="The empty input is not recorded.")
    GOAL = dict(CODE, where="other", problem="Goal unmet: no probe shows the empty input.")
    UNCHANGED = "Review returned must-fix findings again on the unchanged tree."

    def run_steps(self, steps):
        run = steps.run(dict(id="Foundation/Demo", kind="fix", milestone=4, goal="Demo"))
        self.result, self.events = run["result"], run["events"]

    def tasks(self, role):
        return [event["prompt"] for event in self.events if event["type"] == "nashi-" + role]

    def assert_gap_lands(self):
        self.assertEqual(self.result["status"], "landed", self.result)
        classification = [t for t in self.tasks("reviewer") if t.startswith("Classify the disputes")]
        self.assertEqual(len(classification), 1)
        self.assertIn("answered review finding raised again:", classification[0])
        writes = [t for t in self.tasks("implementer") if "classified the disputes below" in t]
        self.assertEqual(len(writes), 1)
        for part in (GAPS, GAP, "Disputed probe finding "):
            self.assertIn(part, writes[0])

    def assert_kept_from_the_implementer(self, *texts):
        sent = [task for event in self.events if event["type"] == "nashi-implementer"
                for task in (event["prompt"], event["handoff"])]
        self.assertTrue(sent)
        for task in sent:
            for text in texts:
                self.assertNotIn(text, task)

    def test_a_returned_probe_finding_reaches_the_implementer_only_as_its_public_gap(self):
        # A probe finding may quote what the holdout records without naming a probe (PROMPT.md §7.4).
        finding = dict(PROBE_REVIEW, problem="The sealed set expects 41977 after two inserts.")
        flagged = dict(finding, repeated=True)
        for name, second, changing in (("unchanged tree", finding, False), ("marked", flagged, True)):
            with self.subTest(name):
                self.run_steps(ReturnedSteps(
                    [{"findings": [finding]}, {"findings": [second]}, classified(number=2), {"findings": []}],
                    authors=[work("Nothing to add for 41977.")], changing=changing))
                # The author does not identify the repeat here; the review does.
                self.assertEqual(self.result["status"], "landed", self.result)
                self.assertTrue(any(f"answered review finding raised again: {GAP}" in t
                                    for t in self.tasks("implementer")))
                self.assert_kept_from_the_implementer("41977", finding["file"])

    def test_a_returned_finding_that_lacks_only_a_recording_becomes_a_gap(self):
        flagged = dict(self.CODE, repeated=True)
        for name, first, second, changing in (
                ("unchanged tree", self.CODE, self.CODE, False),
                ("marked", self.CODE, flagged, True),
                ("goal text", self.GOAL, self.GOAL, True)):
            with self.subTest(name):
                self.run_steps(ReturnedSteps(
                    [{"findings": [first]}, {"findings": [second]}, classified(), {"findings": []}],
                    changing=changing))
                self.assert_gap_lands()

    def test_a_returned_finding_of_any_other_class_ends_the_run(self):
        flagged = dict(self.CODE, repeated=True)
        for kind in ("violation", "crash", "lost-data", "wrong-result", None):
            answer = classified(kind) if kind else {"disputes": []}
            for name, first, second, changing, reason in (
                    ("unchanged tree", self.CODE, self.CODE, False, self.UNCHANGED),
                    ("marked", self.CODE, flagged, True, "answered review finding raised again:"),
                    ("goal text", self.GOAL, self.GOAL, True, self.GOAL["problem"])):
                with self.subTest(name, kind=kind):
                    self.run_steps(ReturnedSteps(
                        [{"findings": [first]}, {"findings": [second]}, answer], changing=changing))
                    self.assertEqual(self.result["status"], "stuck", self.result)
                    self.assertTrue(self.result["reason"].startswith(reason), self.result["reason"])
                    self.assertFalse(any(e.get("command", "").startswith("harness/land ") for e in self.events))

    def test_a_finding_classed_once_is_dropped_when_it_returns_again(self):
        self.run_steps(ReturnedSteps(
            [{"findings": [self.GOAL]}, {"findings": [self.GOAL]}, classified(),
             {"findings": [dict(self.GOAL, repeated=True)]}], changing=True))
        self.assert_gap_lands()
        # The first work, the repair of the first review and the gaps entry; the third review sends nothing back.
        self.assertEqual(len(self.tasks("implementer")), 3)
        self.assertEqual(len(self.tasks("reviewer")), 4)

    def test_a_classed_finding_that_comes_with_something_new_goes_back_and_can_stop_the_landing(self):
        # The reviewer leaves `repeated` unmarked: a golden or a changed line now bears on the point.
        steps = [{"findings": [self.GOAL]}, {"findings": [self.GOAL]}, classified(), {"findings": [self.GOAL]}]
        self.run_steps(ReturnedSteps(steps + [{"findings": []}], changing=True))
        self.assertEqual(self.result["status"], "landed", self.result)
        repairs = [t for t in self.tasks("implementer") if t.startswith("Apply these must-fix review findings")]
        self.assertEqual(len(repairs), 2)
        self.run_steps(ReturnedSteps(
            steps + [{"findings": [self.GOAL]}, classified("wrong-result", number=2)], changing=True))
        self.assertEqual(self.result["status"], "stuck", self.result)
        # The run ends with the gap not yet written listed before the reason.
        self.assertEqual(self.result["reason"], f"answered review finding raised again at {REVIEW['file']}:"
                         f"{REVIEW['line']}: {GAP}\n\n{self.GOAL['problem']}")
        self.assertFalse(any(e.get("command", "").startswith("harness/land ") for e in self.events))

    def test_a_probe_finding_the_author_answered_before_is_classed_before_landing(self):
        finding = dict(PROBE_REVIEW, problem="The empty input has no probe.")
        for kind, status in (("probe-only", "landed"), ("violation", "stuck")):
            with self.subTest(kind=kind):
                self.run_steps(ReturnedSteps(
                    [{"findings": [finding]}, {"findings": [finding]}, classified(kind), {"findings": []}],
                    authors=[work(REFUSAL), work("Same", alreadyAnswered=[1], alreadyAnsweredCurrent=[2])],
                    changing=True))
                self.assertEqual(self.result["status"], status, self.result)
                if status == "landed":
                    self.assertTrue(any(GAP in t for t in self.tasks("implementer")))
                    self.assert_kept_from_the_implementer(finding["problem"], REFUSAL)
                else:
                    self.assertIn(finding["problem"], self.result["reason"])
                    self.assertIn(REFUSAL, self.result["reason"])
                    self.assertFalse(any(e.get("command", "").startswith("harness/land ") for e in self.events))

    def test_a_finding_the_author_path_classed_is_not_classed_again(self):
        finding = dict(PROBE_REVIEW, problem="The empty input has no probe.")
        self.run_steps(ReturnedSteps(
            [{"findings": [finding]}, {"findings": [finding]}, classified(),
             {"findings": [dict(finding, repeated=True)]}, {"findings": []}],
            authors=[work(REFUSAL), work("Same", alreadyAnswered=[1], alreadyAnsweredCurrent=[2])], changing=True))
        self.assertEqual(self.result["status"], "landed", self.result)
        reviews = self.tasks("reviewer")
        self.assertEqual(sum(t.startswith("Classify the disputes") for t in reviews), 1)
        self.assertEqual(len(self.tasks("probe-author")), 2)
        writes = [t for t in self.tasks("implementer") if "classified the disputes below" in t]
        self.assertEqual(len(writes), 1)
        self.assertEqual(writes[0].count("Disputed probe finding "), 1)

    def test_an_implementer_dispute_of_each_class_is_a_gap_or_stops_the_landing(self):
        for kind in ("probe-only", "violation", "crash", "lost-data", "wrong-result"):
            with self.subTest(kind=kind):
                steps = GateSteps(classified(kind))
                self.run_steps(steps)
                self.assertEqual(self.result["status"], "landed" if kind == "probe-only" else "stuck", self.result)
                self.assertEqual(any(e.get("command", "").startswith("harness/land ") for e in self.events),
                                 kind == "probe-only")

    def test_a_closed_set_tells_the_author_and_reviewer_the_counts(self):
        finding = dict(PROBE_REVIEW, problem="Goal unmet: the empty input has no probe.")
        for counts in ((3, 1), (7, 4)):
            with self.subTest(counts=counts):
                self.run_steps(ReturnedSteps([{"findings": [finding]}, {"findings": []}],
                                             authors=[work()], changing=True, counts=counts))
                self.assertEqual(self.result["status"], "landed", self.result)
                told = (f"Public probes of the branch beyond main: {counts[0]}; added since the item started "
                        f"with this goal: {counts[1]}.")
                first, _ = self.tasks("reviewer")
                author, = self.tasks("probe-author")
                for task in (first, author):
                    self.assertIn(told, task)
                    self.assertIn("is closed", task)
                self.assertIn("the goal's count is used up", author)

    def test_a_repeated_mark_must_be_a_boolean(self):
        review_error = runpy.run_path(str(Path(__file__).resolve().parents[1] / "flows/fix.py"))["review_error"]
        self.assertIsNone(review_error({"findings": [dict(self.CODE, repeated=False)]}))
        for value in (1, "yes", None):
            with self.subTest(value=value):
                self.assertEqual(review_error({"findings": [dict(self.CODE, repeated=value)]}),
                                 "findings[0].repeated must be a boolean")


class DisputeGate(unittest.TestCase):
    def run_gate(self, steps, kind="fix"):
        run = steps.run(dict(id="Foundation/Demo", kind=kind, milestone=4, goal="Demo"))
        self.result, self.events = run["result"], run["events"]

    def tasks(self, role):
        return [event["prompt"] for event in self.events if event["type"] == "nashi-" + role]

    def commands(self, start):
        return [i for i, e in enumerate(self.events) if e.get("command", "").startswith(start)]

    def test_probe_only_dispute_is_written_as_open_and_lands(self):
        self.run_gate(GateSteps(classified()))
        self.assertEqual((self.result["status"], self.result["reason"]), ("landed", "abc"))
        first, classification, second = self.tasks("reviewer")
        self.assertIn(f"Dispute 1:\n{DISPUTED}", classification)
        self.assertNotIn("Dispute 1:", first + second)
        repair = self.tasks("implementer")[-1]
        for part in (GAPS, GAP, MARKER, DISPUTED, "When no rule explains the recordings"):
            self.assertIn(part, repair)
        grep, = self.commands("git grep ")
        self.assertEqual(self.events[grep]["command"], f"git grep -q -F -e '{MARKER}' HEAD -- {GAPS}")
        land, = self.commands("harness/land ")
        self.assertLess(grep, land)

    def test_dispute_the_author_identifies_lands_too(self):
        reworded = "Could this API be probed?"
        reason = f"answered probe finding raised again: {reworded}\nProbe author's answer:\n{REFUSAL}"
        steps = GateSteps(classified(number=1), implementers=[
            work(probeFindings=[FINDING]), work(probeFindings=[reworded]), work(), work()],
            authors=[work(REFUSAL), work("Same question", alreadyAnswered=[1], alreadyAnsweredCurrent=[2])])
        self.run_gate(steps)
        self.assertEqual(self.result["status"], "landed", self.result)
        self.assertIn(f"Dispute 1:\n{reason}", self.tasks("reviewer")[1])
        self.assertIn(f"Disputed probe finding {digest(reason)}", self.tasks("implementer")[-1])

    def test_area_item_past_its_second_round_lands(self):
        steps = GateSteps(classified())
        # Two rounds of an earlier run of a kept branch.
        steps.rounds["Foundation/Demo"] = 2
        steps.reset_review_rounds = lambda item: None
        self.run_gate(steps, kind="area")
        self.assertEqual(self.result["status"], "landed", self.result)

    def test_other_classes_and_no_class_end_the_run(self):
        answers = [classified(kind) for kind in ("violation", "crash", "lost-data", "wrong-result")]
        for answer in (*answers, {"disputes": []}):
            with self.subTest(answer=answer):
                self.run_gate(GateSteps(answer))
                self.assertEqual((self.result["status"], self.result["reason"]), ("stuck", DISPUTED))
                self.assertEqual(len(self.tasks("implementer")), 2)
                self.assertEqual(len(self.tasks("reviewer")), 2)
                self.assertEqual(self.commands("harness/land "), [])

    def test_missing_gaps_entry_ends_the_run(self):
        self.run_gate(GateSteps(classified(), written=1))
        self.assertEqual((self.result["status"], self.result["reason"]),
                         ("stuck", f'{DISPUTED}\n\nthe gaps entry "{MARKER}" is missing from {GAPS}'))
        self.assertEqual(len(self.tasks("implementer")), 3)
        self.assertEqual(self.commands("harness/land "), [])

    def test_failed_search_for_the_entry_ends_the_run(self):
        self.run_gate(GateSteps(classified(), written=128))
        self.assertEqual((self.result["status"], self.result["_end_kind"]), ("stuck", "item"))
        self.assertIn(f"git grep could not look for the gaps entry in {GAPS}", self.result["reason"])
        self.assertEqual(self.commands("harness/land "), [])

    def assert_waits_then_lands(self, steps, status):
        """A run that waits keeps the dispute; the next run of the kept branch settles it before Land."""
        self.run_gate(steps)
        self.assertEqual(self.result["status"], status, self.result)
        self.assertNotIn("answered probe finding", self.result["reason"])
        (number, reason, _), = steps.kept_records["Foundation/Demo"]
        self.assertEqual((number, reason), (1, DISPUTED))

        later = GateSteps(classified(), implementers=[work(), work()], authors=[])
        later.kept_records = steps.kept_records
        later.kept_branch = lambda slug: True
        later.behind_main = lambda directory: False
        # Only a record without a classification is put to the reviewer and the implementer again.
        classification = steps.kept_records["Foundation/Demo"][0][2]
        if classification:
            later.answers["nashi-reviewer"] = iter([{"findings": []}] * 2)
        self.run_gate(later)
        self.assertEqual(self.result["status"], "landed", self.result)
        self.assertEqual(len(self.tasks("reviewer")), 1 if classification else 3)
        self.assertEqual(any(MARKER in task for task in self.tasks("implementer")), not classification)
        grep = self.commands("git grep ")[-1]
        self.assertLess(grep, self.commands("harness/land ")[0])
        self.assertEqual(later.kept_records, {})

    def waiting_steps(self, written=0):
        steps = GateSteps(classified(), written)
        steps.answers["nashi-reviewer"] = iter([{"findings": []}])
        return steps

    def test_app_recording_wait_keeps_the_dispute(self):
        steps = self.waiting_steps()
        steps.app_recording_requested = lambda directory, slug: steps.implementers_done() == 2
        steps.implementers_done = lambda: sum(e["type"] == "nashi-implementer" for e in steps.events)
        command = steps.command
        steps.command = lambda directory, line: (
            dict(exit=0, json='{"status":"waiting","paths":[]}', tail="")
            if line.startswith("../../harness/app-recording ") else command(directory, line))
        self.assert_waits_then_lands(steps, "waiting-for-oracle")

    def test_unreachable_mac_keeps_the_dispute(self):
        steps = self.waiting_steps()
        steps.answers["nashi-probe-author"] = iter(
            [work(REFUSAL), work(SECOND, areas=["Foundation/Demo"])])
        steps.answers["nashi-implementer"] = iter([
            work(probeFindings=[FINDING]),
            work(probeFindings=[NEXT], raisedAgain=[1], raisedAgainReasons=[DISPUTE])])
        command = steps.command
        steps.command = lambda directory, line: (
            dict(exit=6, json="", tail="") if line.startswith("harness/oracle-request ") else command(directory, line))
        self.assert_waits_then_lands(steps, "waiting-for-oracle")

    def test_undetermined_codex_check_keeps_the_dispute(self):
        steps = self.waiting_steps()
        steps.branch_changes = lambda directory, paths: (
            "harness/long-run" in paths and sum(e["type"] == "nashi-implementer" for e in steps.events) == 2)
        command = steps.command

        def check(directory, line):
            if line == "git rev-parse --verify HEAD":
                return dict(exit=0, output="a" * 40, tail="")
            if line.startswith("git status "):
                return dict(exit=0, output="", tail="")
            if line.startswith("harness/agent-run --check-"):
                reply = '{"status":"undetermined","reason":"usage limit"}'
                return dict(exit=75, json=reply, output=reply, tail=reply)
            return command(directory, line)

        steps.command = check
        self.assert_waits_then_lands(steps, "blocked")

    def test_landing_wait_keeps_the_classified_dispute(self):
        steps = GateSteps(classified())
        steps.lands = iter([{"status": "waiting-for-oracle", "phases": {"oracle_waiting": True}}])
        self.assert_waits_then_lands(steps, "waiting-for-oracle")

    def test_kept_classified_dispute_without_its_entry_is_asked_for_once(self):
        steps = GateSteps(classified(), written=1, implementers=[work(), work()], authors=[])
        steps.answers["nashi-reviewer"] = iter([{"findings": []}] * 2)
        steps.kept_records["Foundation/Demo"] = [[1, DISPUTED, [GAPS, GAP]]]
        steps.kept_branch = lambda slug: True
        steps.behind_main = lambda directory: False
        self.run_gate(steps)
        self.assertEqual((self.result["status"], self.result["reason"]),
                         ("stuck", f'{DISPUTED}\n\nthe gaps entry "{MARKER}" is missing from {GAPS}'))
        self.assertEqual(sum(MARKER in task for task in self.tasks("implementer")), 1)
        self.assertEqual(self.commands("harness/land "), [])
        self.assertEqual(steps.kept_records, {})

    def test_new_branch_drops_the_kept_disputes(self):
        steps = GateSteps(classified(), implementers=[work()], authors=[])
        steps.kept_records["Foundation/Demo"] = [[1, DISPUTED, None]]
        self.run_gate(steps)
        self.assertEqual(self.result["status"], "landed", self.result)
        self.assertEqual(self.commands("git grep "), [])
        self.assertEqual(steps.kept_records, {})

    def test_stuck_dispute_is_not_kept(self):
        steps = GateSteps(classified("crash"))
        self.run_gate(steps)
        self.assertEqual(self.result["status"], "stuck")
        self.assertEqual(steps.kept_records, {})

    def test_invalid_classification_is_refused(self):
        twice = {"disputes": classified()["disputes"] * 2}
        for answer, diagnostic in (
            ({}, "missing or invalid disputes array"),
            (classified(number=2), "one of the dispute numbers"),
            (classified(number=True), "one of the dispute numbers"),
            (twice, "one of the dispute numbers"),
            (classified("harmless"), "invalid or missing disputes\\[0\\].class"),
            (classified(gaps="Sources/Demo.swift"), "gaps must be docs/known-gaps"),
            (classified(gap=" "), "gap must state what is open"),
        ):
            with self.subTest(answer=answer):
                with self.assertRaisesRegex(AssertionError, diagnostic):
                    self.run_gate(GateSteps(answer))

    def test_classification_naming_a_holdout_probe_is_refused(self):
        with self.assertRaisesRegex(AssertionError, "HoldoutAnswer"):
            self.run_gate(GateSteps(classified(gap="what probe_secret records"), names=["probe_secret"]))

    def test_dispute_naming_a_holdout_probe_is_not_recorded(self):
        self.run_gate(GateSteps(classified(), names=[DISPUTE]))
        self.assertEqual((self.result["status"], self.result["reason"]),
                         ("stuck", "a repeated probe finding names a holdout probe"))
        self.assertEqual(self.tasks("reviewer"), [])


class RoleHandoffs(unittest.TestCase):
    def run_flow(self, implementers, authors, reviews=(), lands=(), kind="fix"):
        steps = HandoffSteps(implementers, authors, list(reviews), lands)
        run = steps.run(dict(id="Foundation/Demo", kind=kind, milestone=4, goal="Demo"))
        self.result = run["result"]
        self.events = run["events"]

    def tasks(self, role):
        return [event["prompt"] for event in self.events if event["type"] == "nashi-" + role]

    def assert_exchange(self, task, number, finding, summary):
        self.assertIn(f"Probe finding {number}:\n{finding}\nProbe author's answer:\nsummary:\n{summary}", task)

    def test_app_tree_oracle_unavailable_parks_without_a_repair_worker(self):
        for status in ("waiting-for-oracle", "check-failed"):
            with self.subTest(status=status):
                self.run_flow([work()], [], lands=[{"status": status, "phases": {"oracle_waiting": True}}])
                self.assertEqual(self.result["status"], "waiting-for-oracle")
                self.assertEqual(len(self.tasks("implementer")), 1)
                self.assertFalse(any("failure-origin" in event.get("command", "") for event in self.events))

    def test_refusal_reaches_next_implementer_verbatim(self):
        self.run_flow([work(probeFindings=[FINDING]), work()],
                      [work(REFUSAL, probeFindings=["Current runtime excludes the API."], areas=[])])
        self.assertEqual(self.result["status"], "landed")
        _, repair = self.tasks("implementer")
        self.assert_exchange(repair, 1, FINDING, REFUSAL)
        self.assertIn("probeFindings[0]:\nCurrent runtime excludes the API.\nareas:\n[]", repair)

    def test_new_finding_goes_to_each_continued_worker(self):
        self.run_flow([work(probeFindings=[FINDING]), work(probeFindings=[NEXT]), work()],
                      [work(REFUSAL), work(SECOND)])
        self.assertEqual(self.result["status"], "landed")
        _, author = self.tasks("probe-author")
        self.assertEqual(json.loads(author.splitlines()[1]), [NEXT])
        self.assertNotIn(REFUSAL, author)
        self.assertNotIn("Goal of the item:", author)
        _, second, repair = self.tasks("implementer")
        self.assert_exchange(second, 1, FINDING, REFUSAL)
        self.assertNotIn(SECOND, second)
        self.assertNotIn(REFUSAL, repair)
        self.assertNotIn("Goal of the item:", repair)
        self.assert_exchange(repair, 2, NEXT, SECOND)

    def test_long_probe_findings_keep_author_directions_in_both_tasks(self):
        finding = "Record the full callback sequence. " + "観" * 3000
        steps = HandoffSteps([work(probeFindings=[FINDING]), work(probeFindings=[finding]), work()],
                             [work(REFUSAL), work(SECOND)], [], [])
        run = steps.run(dict(id="Foundation/Demo", kind="fix", milestone=4, goal="Demo"))
        self.assertEqual(run["result"]["status"], "landed", run["result"])
        _, turn = (event for event in run["events"] if event["type"] == "nashi-probe-author")
        self.assertEqual(turn["mode"], "continued")
        flow = runpy.run_path(str(steps.path))
        for prompt in (turn["prompt"], turn["handoff"]):
            self.assertIn("Answer these findings in the probes or the spec memo", prompt)
            self.assertIn("Current finding numbers in order: [2].", prompt)
            self.assertIn(flow["CLOSED_SET"], prompt)
            self.assertIn(flow["DECLINED_WORDS"], prompt)
            self.assertNotIn(finding, prompt)
            paths = re.findall(r"Read the complete current probe findings at (.+) using cat or sed -n\.", prompt)
            self.assertEqual(len(paths), 1)
            self.assertEqual(json.loads(Path(paths[0]).read_text(encoding="utf-8")), [finding])
        steps._scratch.cleanup()

    def test_long_review_findings_keep_implementer_directions_inline(self):
        review = dict(REVIEW, problem="Wrong callback order. " + "x" * 22000)
        steps = HandoffSteps([work(), work()], [], [{"findings": [review]}], [])
        run = steps.run(dict(id="Foundation/Demo", kind="fix", milestone=4, goal="Demo"))
        self.assertEqual(run["result"]["status"], "landed", run["result"])
        _, turn = (event for event in run["events"] if event["type"] == "nashi-implementer")
        for prompt in (turn["prompt"], turn["handoff"]):
            self.assertIn("Apply these must-fix review findings and commit.", prompt)
            self.assertIn("Report under probeFindings any you cannot settle", prompt)
            paths = re.findall(r"Read the complete must-fix review findings at (.+) using cat or sed -n\.", prompt)
            self.assertEqual(len(paths), 1)
            self.assertEqual(json.loads(Path(paths[0]).read_text(encoding="utf-8")), [review])
        steps._scratch.cleanup()

    def test_reviewer_receives_previous_findings_and_implementer_answer(self):
        summary = "Fixed callback order.\nThe coverage question remains."
        self.run_flow([work(), work(summary, probeFindings=[FINDING]), work()],
                      [work(SECOND)], [{"findings": [REVIEW]}])
        self.assertEqual(self.result["status"], "landed")
        _, reviewer = self.tasks("reviewer")
        self.assertIn("\nReview findings:\n" + compact([REVIEW]), reviewer)
        self.assertIn(f"Implementer's answer:\nsummary:\n{summary}\nprobeFindings[0]:\n{FINDING}",
                      reviewer)
        _, review_repair, implementer = self.tasks("implementer")
        self.assertIn(REVIEW["problem"], review_repair)
        self.assertNotIn(REVIEW["problem"], implementer)
        reviewers = [event for event in self.events if event["type"] == "nashi-reviewer"]
        self.assertEqual([event["mode"] for event in reviewers], ["fresh", "fresh"])
        self.assertEqual([event["handoff"] for event in reviewers], [event["prompt"] for event in reviewers])

    def assert_answered_stop(self, finding, explanation=""):
        self.assertEqual(self.result["status"], "stuck")
        self.assertEqual(self.result["reason"], f"answered probe finding raised again: {finding}\n"
                                                f"{explanation}Probe author's answer:\n{REFUSAL}")

    def test_implementer_raises_answered_finding_by_number(self):
        self.run_flow([work(probeFindings=[FINDING]), work(raisedAgain=[1], raisedAgainReasons=[DISPUTE])],
                      [work(REFUSAL, probeFindings=[NEXT], areas=[])], kind="area")
        self.assert_answered_stop(FINDING, DISPUTE + "\n")
        self.assertEqual(len(self.tasks("probe-author")), 1)
        self.assertEqual(self.tasks("reviewer"), [])

    def test_answered_finding_stops_even_with_unmet(self):
        self.run_flow([work(probeFindings=[FINDING]), work(raisedAgain=[1], raisedAgainReasons=[DISPUTE], unmet="Still blocked.")],
                      [work(REFUSAL)], kind="area")
        self.assert_answered_stop(FINDING, DISPUTE + "\n")
        self.assertEqual(len(self.tasks("implementer")), 2)
        self.assertEqual(len(self.tasks("probe-author")), 1)

    def test_findings_with_unmet_go_directly_to_the_author(self):
        self.run_flow([work(probeFindings=[FINDING], unmet="Missing the observation."), work()],
                      [work(SECOND)])
        self.assertEqual(self.result["status"], "landed")
        _, followup = self.tasks("implementer")
        self.assert_exchange(followup, 1, FINDING, SECOND)

    def test_author_identifies_reworded_finding(self):
        self.run_flow([work(probeFindings=[FINDING]), work(probeFindings=["Could this API be probed?"])],
                      [work(REFUSAL), work("Same question", alreadyAnswered=[1], alreadyAnsweredCurrent=[2])],
                      kind="area")
        self.assert_answered_stop("Could this API be probed?")
        self.assertEqual(len(self.tasks("probe-author")), 2)
        self.assertEqual(self.tasks("reviewer"), [])

    def test_disputes_stay_out_of_later_handoffs_and_stop_after_review(self):
        earlier = "An earlier finding about callback inputs."
        reworded = "Could the oracle capture the callback inputs?"
        self.run_flow([
            work(probeFindings=[FINDING, earlier]),
            work(probeFindings=[reworded, NEXT], raisedAgain=[1], raisedAgainReasons=[DISPUTE]),
            work(),
        ], [work(REFUSAL), work(SECOND, areas=["Foundation/Demo"],
                                alreadyAnswered=[2], alreadyAnsweredCurrent=[3])], kind="area")
        self.assertEqual((self.result["status"], self.result["reason"]), (
            "stuck",
            f"answered probe finding raised again: {FINDING}\n{DISPUTE}\nProbe author's answer:\n{REFUSAL}\n\n"
            f"answered probe finding raised again: {reworded}\nProbe author's answer:\n{REFUSAL}",
        ))
        first, second = self.tasks("probe-author")
        self.assertIn(earlier, first)
        self.assertEqual(json.loads(second.splitlines()[1]), [reworded, NEXT])
        last_author = [event for event in self.events if event["type"] == "nashi-probe-author"][-1]
        self.assertIn("Available finding numbers for alreadyAnswered: [2].", last_author["handoff"])
        self.assertNotIn(FINDING, last_author["handoff"])
        final_implementer = [event for event in self.events if event["type"] == "nashi-implementer"][-1]
        for task in (final_implementer["prompt"], final_implementer["handoff"]):
            self.assert_exchange(task, 4, NEXT, SECOND)
            self.assertIn("Available finding numbers for raisedAgain: [4].", task)
            for withheld in (FINDING, earlier, reworded, DISPUTE):
                self.assertNotIn(withheld, task)
        self.assertEqual(len(self.tasks("reviewer")), 1)
        commands = [event["command"] for event in self.events if event["type"] == "nashi-runner"]
        request = next(index for index, event in enumerate(self.events)
                       if event.get("command") == "harness/oracle-request --area Foundation/Demo")
        goldens = next(index for index, event in enumerate(self.events)
                       if event.get("command", "").startswith("../../harness/commit-goldens "))
        review = next(index for index, event in enumerate(self.events) if event["type"] == "nashi-reviewer")
        self.assertLess(request, goldens)
        self.assertLess(goldens, self.events.index(final_implementer))
        self.assertLess(self.events.index(final_implementer), review)
        self.assertFalse(any(cmd.startswith(("harness/land ", "harness/preland-lints ")) for cmd in commands))

    def test_review_routed_exchange_stays_with_probe_author(self):
        review_finding = dict(PROBE_REVIEW, problem="Review-only observation")
        advisory = dict(REVIEW, mustFix=False, problem="Advisory observation")
        steps = HandoffSteps([work(), work(probeFindings=[FINDING]), work()],
                             [work(REFUSAL), work("Same question", alreadyAnswered=[1], alreadyAnsweredCurrent=[2])],
                             [{"findings": [review_finding, REVIEW, advisory]}], [])
        run = steps.run(dict(id="Foundation/Demo", kind="fix", milestone=4, goal="Demo"))
        self.result, self.events = run["result"], run["events"]
        # The author can identify a finding even when its first answer was withheld.
        self.assertEqual(self.result["status"], "landed")
        _, before_answer, after_answer = self.tasks("implementer")
        self.assertIn(REVIEW["problem"], before_answer)
        handoffs = [event["handoff"] for event in self.events
                    if event["type"] == "nashi-implementer"]
        self.assertIn(REVIEW["problem"], handoffs[1])
        for task in (before_answer, after_answer, *handoffs):
            for withheld in (review_finding["problem"], advisory["problem"], REFUSAL):
                self.assertNotIn(withheld, task)
        self.assert_exchange(after_answer, 2, FINDING, "Same question")
        self.assertNotIn(REFUSAL, self.tasks("probe-author")[1])

    def test_advisory_only_review_stays_out_of_landing_repair_handoff(self):
        advisory = dict(PROBE_REVIEW, mustFix=False)
        dirty = dict(status="dirty", item="Foundation/Demo", protected=False, paths=["Sources/Demo.swift"])
        self.run_flow([work(), work()], [], [{"findings": [advisory]}], [dirty])
        self.assertEqual(self.result["status"], "landed")
        _, repair = [event for event in self.events if event["type"] == "nashi-implementer"]
        self.assertIn("Landing found uncommitted changes", repair["handoff"])
        self.assertNotIn(advisory["problem"], repair["handoff"])

    def test_landing_diagnostic_survives_later_probe_handoff(self):
        dirty = dict(status="dirty", item="Foundation/Demo", protected=False, paths=["Sources/Demo.swift"])
        self.run_flow([work(), work(probeFindings=[FINDING]), work()], [work(REFUSAL)],
                      [{"findings": []}], [dirty])
        self.assertEqual(self.result["status"], "landed")
        _, landing_repair, probe_repair = self.tasks("implementer")
        diagnostic = 'Landing found uncommitted changes in ["Sources/Demo.swift"].'
        self.assertIn(diagnostic, landing_repair)
        self.assertNotIn(diagnostic, probe_repair)
        self.assertIn(diagnostic, [event for event in self.events
                                   if event["type"] == "nashi-implementer"][-1]["handoff"])
        self.assert_exchange(probe_repair, 1, FINDING, REFUSAL)

    def test_implementer_finding_of_a_landing_repair_is_bound_in_a_closed_set(self):
        units = [["tools/lint-integrity", "lint-integrity: docs/spec/Foundation/Demo.md: stale"],
                 ["tools/conform --goldens", "a golden is missing"]]
        failed = dict(status="check-failed", output="check.out")
        for findings in ([FINDING], []):
            with self.subTest(findings=findings):
                steps = LandingSteps([work(), work(probeFindings=findings), work()],
                                     [work(REFUSAL)], [{"findings": []}], [failed], units)
                run = steps.run(dict(id="Foundation/Demo", kind="fix", milestone=4, goal="Demo"))
                self.assertEqual(run["result"]["status"], "landed", run["result"])
                author, = [e["prompt"] for e in run["events"] if e["type"] == "nashi-probe-author"]
                self.assertIn("(repair, add, or say why not)", author)
                self.assertIn(units[1][1], author)
                self.assertEqual("The probe set of this item is closed" in author, bool(findings))
                self.assertEqual("holds for the findings numbered [2]." in author, bool(findings))

    def test_repeated_finding_requires_one_nonblank_explanation(self):
        for reasons in ([], [42], [" "], ["First line.\nSecond line."], [DISPUTE, NEXT], DISPUTE):
            with self.subTest(reasons=reasons):
                with self.assertRaisesRegex(AssertionError, "expected one nonblank sentence"):
                    self.run_flow([work(probeFindings=[FINDING]),
                                   work(raisedAgain=[1], raisedAgainReasons=reasons)], [work(REFUSAL)])

    def test_author_repeat_requires_a_current_finding_number(self):
        for matches, diagnostic in (
            ([], "expected one alreadyAnsweredCurrent number per alreadyAnswered number"),
            ([1], "expected an array of available finding numbers in alreadyAnsweredCurrent"),
        ):
            with self.subTest(matches=matches):
                with self.assertRaisesRegex(AssertionError, diagnostic):
                    self.run_flow([work(probeFindings=[FINDING]), work(probeFindings=[NEXT])],
                                  [work(REFUSAL), work(SECOND, alreadyAnswered=[1],
                                                       alreadyAnsweredCurrent=matches)])

    def test_finding_numbers_must_be_distinct_integers_from_the_task(self):
        for numbers in ([True], [1.0], [float("nan")], [float("inf")], [0], [2], [1, 1], "1"):
            with self.subTest(numbers=numbers):
                message = ("duplicate finding number in raisedAgain" if numbers == [1, 1] else
                           "expected an array of available finding numbers in raisedAgain")
                with self.assertRaisesRegex(AssertionError, message):
                    self.run_flow([work(probeFindings=[FINDING]), work(raisedAgain=numbers)], [work(REFUSAL)])


GOAL = "Demo. Probes follow ADR-0001."
WIDER = "Demo, with three new probes. Probes follow ADR-0001."
ADR = "## ADR-0001 — Count\n\n- Decision: repairs are small. At most no new probe is added.\n\n"
NEW_ADR = "## ADR-0001 — Count\n\n- Decision: repairs are small. At most two new probes are added.\n\n"
OTHER_ADR = "## ADR-0002 — Other\n\nNothing of probes.\n"


class DeclinedSteps(HandoffSteps):
    """An answer given as (change, answer) applies the change to main before it is returned."""

    def __init__(self, implementers, authors, reviews=(), *, names=()):
        super().__init__(implementers, authors, list(reviews), [])
        self.main, self.names = {}, names
        self.set_goal(GOAL)
        self.set_decisions(ADR + OTHER_ADR)

    def set_goal(self, goal):
        self.main["BACKLOG.md"] = f"- [ ] fix Foundation/Other -- Other.\n- [ ] fix Foundation/Demo -- {goal}\n"

    def set_decisions(self, text):
        self.main["DECISIONS.md"] = text

    def main_file(self, directory, path):
        return self.main[path]

    behind = False

    def behind_main(self, directory):
        return self.behind

    def record_start_rebase(self, before, after):
        pass

    def command(self, directory, command):
        if command.startswith("harness/preland-lints --rebase-only "):
            reply = json.dumps(dict(status="clean", item="Foundation/Demo"))
            return dict(exit=0, json=reply, output=reply, tail=reply)
        return super().command(directory, command)

    def main_goal(self, directory, item):
        return dict(line.removeprefix("- [ ] fix ").split(" -- ", 1)
                    for line in self.main["BACKLOG.md"].splitlines()).get(item)

    def probe_counts(self, directory, item):
        return 4, 1

    def names_holdout(self, directory, text):
        return any(name in text for name in self.names)

    def answer(self, role, prompt):
        answer = super().answer(role, prompt)
        if isinstance(answer, tuple):
            change, answer = answer
            change(self)
        return answer


def declined(summary=REFUSAL, number=1, probes=0, **fields):
    return work(summary, declinedForCount=[dict(number=number, probes=probes)], **fields)


def wider_goal(steps):
    steps.set_goal(WIDER)


def raised(number=1, change=None):
    answer = work(raisedAgain=[number], raisedAgainReasons=[DISPUTE])
    return (change, answer) if change else answer


class DeclinedForCount(unittest.TestCase):
    """harness/item-result.md, a finding declined for want of an allowance."""

    def run_flow(self, implementers, authors, reviews=(), *, kind="fix", **fields):
        self.steps = DeclinedSteps(implementers, authors, reviews, **fields)
        run = self.steps.run(dict(id="Foundation/Demo", kind=kind, milestone=4, goal=GOAL))
        self.result, self.events = run["result"], run["events"]

    def tasks(self, role):
        return [event["prompt"] for event in self.events if event["type"] == "nashi-" + role]

    def assert_asked_again(self, *changed):
        self.assertEqual(self.result["status"], "landed", self.result)
        first, second = self.tasks("probe-author")
        finding, = json.loads(second.splitlines()[1])
        for text in (FINDING, DISPUTE, "to give 0 new probes", *changed):
            self.assertIn(text, finding)
        self.assertIn("beyond main: 4; added since the item started with this goal: 1", second)

    def assert_stopped(self, authors=1):
        self.assertEqual(self.result["status"], "stuck", self.result)
        self.assertIn(f"answered probe finding raised again: {FINDING}", self.result["reason"])
        self.assertEqual(len(self.tasks("probe-author")), authors)

    def test_the_first_request_gives_the_adr_sentence_on_probes_from_main(self):
        self.run_flow([work(probeFindings=[FINDING]), work()], [work(REFUSAL)])
        task, = self.tasks("probe-author")
        self.assertIn("ADR-0001: At most no new probe is added.", task)
        self.assertNotIn("repairs are small", task)
        self.assertNotIn("Nothing of probes", task)

    def test_the_area_flow_gives_the_sentence_to_the_first_probe_author_too(self):
        steps = DeclinedSteps([work()], [work()])
        steps.path = steps.path.with_name("area.py")
        steps.answers["nashi-spec-author"] = iter([work()])
        steps.run(dict(id="Foundation/Demo", kind="area", milestone=4, goal=GOAL))
        task = next(event["prompt"] for event in steps.events if event["type"] == "nashi-probe-author")
        self.assertIn("ADR-0001: At most no new probe is added.", task)

    def test_a_changed_goal_text_makes_the_finding_new(self):
        self.run_flow([work(probeFindings=[FINDING]), raised(change=wider_goal), work()], [declined(), work(SECOND)])
        self.assert_asked_again(f"on main now: {WIDER}")

    def test_a_changed_adr_makes_the_finding_new(self):
        self.run_flow([work(probeFindings=[FINDING]),
                       raised(change=lambda steps: steps.set_decisions(NEW_ADR + OTHER_ADR)), work()],
                      [declined(), work(SECOND)])
        self.assert_asked_again("ADR-0001, on main now:", "At most two new probes are added.")
        self.assertNotIn("The goal of the item's line, on main now", self.tasks("probe-author")[1])

    def test_an_adr_that_is_gone_makes_the_finding_new(self):
        self.run_flow([work(probeFindings=[FINDING]), raised(change=lambda steps: steps.set_decisions(OTHER_ADR)), work()],
                      [declined(), work(SECOND)])
        self.assert_asked_again("ADR-0001 is no longer in DECISIONS.md on main.")

    def test_unchanged_texts_keep_the_rule_for_findings_that_come_back(self):
        self.run_flow([work(probeFindings=[FINDING]),
                       raised(change=lambda steps: steps.set_decisions(ADR + OTHER_ADR + "More.\n"))], [declined()], kind="area")
        self.assert_stopped()

    def test_a_second_return_on_the_same_texts_stops(self):
        self.run_flow([work(probeFindings=[FINDING]), raised(change=wider_goal), raised(2)],
                      [declined(), declined("The count is used up.", number=2, probes=3)], kind="area")
        self.assertEqual(self.result["status"], "stuck", self.result)
        self.assertIn("Probe author's answer:\nThe count is used up.", self.result["reason"])
        self.assertEqual(len(self.tasks("probe-author")), 2)

    def test_an_answer_without_the_field_is_treated_as_before(self):
        self.run_flow([work(probeFindings=[FINDING]), raised(change=wider_goal)], [work(REFUSAL)], kind="area")
        self.assert_stopped()

    def test_a_finding_that_names_a_holdout_probe_is_treated_as_before(self):
        self.run_flow([work(probeFindings=[FINDING]), raised(change=wider_goal)], [declined()], names=("naïve",), kind="area")
        self.assertEqual((self.result["status"], self.result["reason"]),
                         ("stuck", "a repeated probe finding names a holdout probe"))
        self.assertEqual(len(self.tasks("probe-author")), 1)

    def test_a_repeat_the_author_matches_is_handed_to_it_again(self):
        reworded = "Could the oracle record this input?"
        self.run_flow([work(probeFindings=[FINDING]), (wider_goal, work(probeFindings=[reworded])), work()],
                      [declined(), work("Same", alreadyAnswered=[1], alreadyAnsweredCurrent=[2]), work(SECOND)])
        self.assertEqual(self.result["status"], "landed", self.result)
        _, _, third = self.tasks("probe-author")
        finding, = json.loads(third.splitlines()[1])
        for text in (reworded, f"on main now: {WIDER}"):
            self.assertIn(text, finding)
        self.assertIn("beyond main: 4", third)
        self.assertIn("Available finding numbers for alreadyAnswered: [].", third)

    def test_a_repeat_the_author_matches_on_unchanged_texts_is_a_dispute(self):
        self.run_flow([work(probeFindings=[FINDING]), work(probeFindings=["Again?"])],
                      [declined(), work("Same", alreadyAnswered=[1], alreadyAnsweredCurrent=[2])], kind="area")
        self.assertEqual(self.result["status"], "stuck", self.result)
        self.assertIn("answered probe finding raised again: Again?", self.result["reason"])
        self.assertEqual(len(self.tasks("probe-author")), 2)

    def test_the_reviewer_raises_a_declined_finding_after_a_change(self):
        again = dict(REVIEW, where="other", declined=1)
        self.run_flow([work(probeFindings=[FINDING]), (wider_goal, work()), work()], [declined(), work(SECOND)],
                      [{"findings": [again]}])
        self.assertEqual(self.result["status"], "landed", self.result)
        self.assertIn(f"Probe finding 1: {FINDING}", self.tasks("reviewer")[0])
        second = self.tasks("probe-author")[1]
        finding, = json.loads(second.splitlines()[1])
        for text in (REVIEW["problem"], f"on main now: {WIDER}"):
            self.assertIn(text, finding)
        self.assertIn("beyond main: 4", second)
        self.assertNotIn(REVIEW["problem"], self.tasks("implementer")[-1].split("Last review:")[0])

    def test_the_reviewer_cannot_raise_one_whose_texts_are_unchanged(self):
        with self.assertRaisesRegex(AssertionError, r"findings\[0\].declined must be one of \[\]"):
            self.run_flow([work(probeFindings=[FINDING]), work()], [declined()],
                          [{"findings": [dict(REVIEW, declined=1)]}])
        self.assertNotIn("declined only for want", self.steps.events[-1]["prompt"])

    def test_a_declined_review_finding_the_implementer_raises_again_is_new(self):
        self.run_flow([work(), (wider_goal, work(probeFindings=["Again?"])), work()],
                      [declined(), work("Same", alreadyAnswered=[1], alreadyAnsweredCurrent=[2]), work(SECOND)],
                      [{"findings": [PROBE_REVIEW]}])
        self.assertEqual(self.result["status"], "landed", self.result)
        _, _, third = self.tasks("probe-author")
        finding, = json.loads(third.splitlines()[1])
        for text in ("Again?", f"on main now: {WIDER}"):
            self.assertIn(text, finding)

    def test_a_refusal_goes_on_to_the_number_that_brought_it_back(self):
        self.run_flow([work(), work(probeFindings=["Again?"]), raised(2, wider_goal), work()],
                      [declined(), work("Same", alreadyAnswered=[1], alreadyAnsweredCurrent=[2]), work(SECOND)],
                      [{"findings": [PROBE_REVIEW]}])
        self.assertEqual(self.result["status"], "landed", self.result)
        _, _, third = self.tasks("probe-author")
        finding, = json.loads(third.splitlines()[1])
        for text in ("Again?", "to give 0 new probes", f"on main now: {WIDER}"):
            self.assertIn(text, finding)

    def test_reopening_drops_every_number_of_the_refusal(self):
        self.run_flow([work(), work(probeFindings=["Again?"]), raised(2, wider_goal),
                       work(probeFindings=["Once more?"]), work()],
                      [declined(), work("Same", alreadyAnswered=[1], alreadyAnsweredCurrent=[2]),
                       declined("The count is used up.", number=3, probes=3), work("Looked at.")],
                      [{"findings": [PROBE_REVIEW]}])
        self.assertEqual(self.result["status"], "landed", self.result)
        self.assertNotIn("declined only for want", self.tasks("reviewer")[-1])
        self.assertIn("Available finding numbers for alreadyAnswered: [3].", self.tasks("probe-author")[-1])

    def test_two_numbers_of_one_refusal_matched_together_reopen_once(self):
        self.run_flow([work(), work(probeFindings=["Again?"]),
                       (wider_goal, work(probeFindings=["First?", "Second?"])), work()],
                      [declined(), work("Same", alreadyAnswered=[1], alreadyAnsweredCurrent=[2]),
                       work("Same", alreadyAnswered=[1, 2], alreadyAnsweredCurrent=[3, 4]), work(SECOND)],
                      [{"findings": [PROBE_REVIEW]}])
        self.assertEqual(self.result["status"], "landed", self.result)
        last = self.tasks("probe-author")[-1]
        first, second = json.loads(last.splitlines()[1])
        self.assertIn("First?", first)
        self.assertIn("Second?", second)
        self.assertIn("Available finding numbers for alreadyAnswered: [].", last)

    def test_a_withheld_finding_matched_with_a_declined_one_is_a_dispute(self):
        withheld = flow_common.WithheldFinding.from_text("A withheld finding.", "what it said")
        self.run_flow([work(probeFindings=[FINDING]), (wider_goal, work(probeFindings=[withheld]))],
                      [declined(), work("Same", alreadyAnswered=[1], alreadyAnsweredCurrent=[2])], kind="area")
        self.assertEqual(self.result["status"], "stuck", self.result)
        self.assertIn("answered probe finding raised again: A withheld finding.", self.result["reason"])
        self.assertEqual(len(self.tasks("probe-author")), 2)

    def test_the_question_on_main_offers_no_reopened_number_and_keeps_its_finding(self):
        def refused(steps):
            wider_goal(steps)
            steps.refusal, steps.behind = "a refused command", True

        def allowed(steps):
            steps.refusal = None

        blocked = work(raisedAgain=[1], raisedAgainReasons=[DISPUTE], unmet="Blocked.")
        self.run_flow([work(probeFindings=[FINDING]), (refused, blocked), (allowed, work()), work()],
                      [declined(), work(SECOND)])
        self.assertEqual(self.result["status"], "landed", self.result)
        question = self.tasks("implementer")[2]
        self.assertIn("This branch lacked commits of main", question)
        self.assertIn("Available finding numbers for raisedAgain: [].", question)
        finding, = json.loads(self.tasks("probe-author")[1].splitlines()[1])
        self.assertIn(DISPUTE, finding)

    def test_a_wrapped_sentence_of_an_adr_is_given_whole(self):
        section = ("## ADR-0001 \u2014 Count\n\n- Decision: repairs are small. At most\n  two new public\n"
                   "probes are added.\n- Other: nothing.\n\nA probe is\nwrapped here too.\n")
        self.assertEqual(flow_common.probe_sentences(section),
                         ["At most two new public probes are added.", "A probe is wrapped here too."])

    def test_the_field_names_current_numbers_and_counts(self):
        for entry in (dict(number=9, probes=0), dict(number=1, probes=-1), dict(number=1, probes=True),
                      dict(number=1)):
            with self.subTest(entry=entry), self.assertRaisesRegex(AssertionError, "declinedForCount"):
                self.run_flow([work(probeFindings=[FINDING])], [work(REFUSAL, declinedForCount=[entry])])


class AuthorSchema(unittest.TestCase):
    def test_the_field_is_in_the_probe_authors_schema_alone(self):
        self.assertIn("declinedForCount", flow_common.AUTHOR_WORK["properties"])
        self.assertNotIn("declinedForCount", flow_common.HANDOFF_WORK["properties"])


class MainTexts(unittest.TestCase):
    """What run-flow reads for the two texts, in a repository whose branch differs from main."""

    def test_main_is_read_and_not_the_item_branch(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)

            def git(*args):
                subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@example.com", *args], cwd=root,
                               check=True, capture_output=True, timeout=HANG_LIMIT)

            git("init", "-q", "-b", "main")
            (root / "DECISIONS.md").write_text(ADR)
            (root / "BACKLOG.md").write_text("## M1\n\n- [ ] fix Foundation/Demo after=a/b -- Main -- goal.\n"
                                             "- [ ] fix a/b -- Other.\n")
            (root / "tools").mkdir()
            shutil.copy2(Path(__file__).resolve().parents[2] / "tools/next-work", root / "tools")
            git("add", "DECISIONS.md", "BACKLOG.md")
            git("commit", "-qm", "main")
            git("switch", "-qc", "item/branch")
            (root / "DECISIONS.md").write_text(NEW_ADR)
            (root / "BACKLOG.md").write_text("- [ ] fix Foundation/Demo -- Branch goal.\n")
            git("commit", "-qam", "branch")
            loader = SourceFileLoader("run_flow_main_texts", str(Path(__file__).resolve().parents[1] / "run-flow"))
            module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
            with patch.object(sys, "dont_write_bytecode", True):
                loader.exec_module(module)
            module.ROOT = root
            driver = module.Driver("fix", "Foundation/Demo")
            driver.common = flow_common
            self.assertEqual(driver.main_file(".", "DECISIONS.md"), ADR)
            self.assertEqual(driver.main_goal(".", "Foundation/Demo"), "Main -- goal.")
            self.assertIsNone(driver.main_goal(".", "Foundation/Absent"))
            with self.assertRaises(module.HarnessDefect):
                driver.main_file(".", "NOTES.md")
            git("switch", "-q", "main")
            (root / "BACKLOG.md").write_text("- [ ] fix a/b -- One.\n- [ ] fix a/b -- Twice.\n")
            git("commit", "-qam", "duplicated")
            with self.assertRaisesRegex(module.HarnessDefect, "duplicate item a/b"):
                driver.main_goal(".", "a/b")


if __name__ == "__main__":
    unittest.main()
