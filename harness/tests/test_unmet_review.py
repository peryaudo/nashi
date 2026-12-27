# SPDX-License-Identifier: Apache-2.0
"""Work, Review and landing across the unmet verdict protocol in item-result.md."""
from pathlib import Path
import json
import unittest

import test_dispatch as fixture


POINT = "The uncommon input has no independent measurement."
SECOND = "The required result is still wrong."
NOTE = "docs/spec/Foundation/Demo.md"
OPEN = dict(number=1, verdict="open", reason="The ordinary result matches and the rare input is unchanged.", file=NOTE)
HOLDS = dict(number=1, verdict="holds", reason="This result is a condition of the landing.")


def review(*verdicts):
    return {"output": json.dumps(dict(findings=[], unmetVerdicts=verdicts))}


class UnmetReviewTest(fixture.Scratch):
    def run_work(self, workers, reviewers=(), *, kind="fix"):
        self.scenario(dict(implementer=dict(turns=workers), reviewer=dict(turns=reviewers)))
        args = dict(fixture.ARGS, kind=kind)
        if kind == "app":
            args["goal"] = "Make the app command `false` pass."
        return self.flow("area" if kind == "area" else "fix", args)

    def roles(self):
        return [call["role"] for call in self.calls()]

    def test_open_requires_a_committed_note_and_reaches_the_planner(self):
        result = self.run_work([{"unmet": POINT}, {"unmet": POINT, "noWrite": True},
                                {"write": NOTE, "contents": POINT + "\n"}],
                               [review(OPEN), review()])
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(result["forPlanner"]["openUnmet"],
                         [dict(point=POINT, verdict="open", reason=OPEN["reason"], file=NOTE)])
        self.assertEqual(fixture.git(self.root, "show", f"main:{NOTE}"), POINT + "\n")
        first, later = [call["task"] for call in self.calls() if call["role"] == "reviewer"]
        self.assertIn(POINT, first)
        self.assertIn(OPEN["reason"], later)

    def test_landing_repairs_a_note_lost_in_its_final_rebase(self):
        root = Path(self.root)
        fixture.write(root / NOTE, POINT + "\n")
        fixture.write(root / "Makefile",
                      "build:\n\ttrue\ncheck:\n"
                      "\t@root=$$(git rev-parse --path-format=absolute --git-common-dir)/..; "
                      'if [ -f "$$root/.git/advance-once" ]; then '
                      'cd "$$root" && sh .git/advance-once && rm .git/advance-once; fi\n')
        fixture.git(root, "add", "--", "Makefile", NOTE)
        fixture.git(root, "commit", "-qm", "Set up a late main change", "--", "Makefile", NOTE)
        fixture.write(root / ".git/advance-once",
                      f"printf 'Unrelated memo.\\n' > {NOTE} && "
                      f"git commit -qm 'Change the note on main' -- {NOTE}\n")
        result = self.run_work([{"unmet": POINT}, {"unmet": POINT, "noWrite": True},
                                {"write": NOTE, "contents": POINT + "\n"}], [review(OPEN), review()])
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual([entry["point"] for entry in result["forPlanner"]["openUnmet"]], [POINT])
        repair = [call["task"] for call in self.calls() if call["role"] == "implementer"][-1]
        self.assertIn("Restore the required open goal notes", repair)
        self.assertEqual(fixture.git(root, "show", f"main:{NOTE}"), POINT + "\n")

    def assert_resumed_open_verdict(self, kind):
        if kind == "area":
            root = Path(self.root)
            fixture.write(root / "harness/oracle-request", "#!/bin/sh\necho '{\"id\":\"fixture\"}'\n", 0o755)
            fixture.write(root / "harness/commit-goldens", "#!/bin/sh\nexit 0\n", 0o755)
            fixture.git(root, "add", "--", "harness/oracle-request", "harness/commit-goldens")
            fixture.git(root, "commit", "-qm", "Use the fixture oracle", "--",
                        "harness/oracle-request", "harness/commit-goldens")
        preland = Path(self.root, "harness/preland-lints")
        original = preland.read_text()
        payload = json.dumps(dict(status="error", cause="git-lock", reason="fixture lock"))
        fixture.write(preland, f"#!/bin/sh\necho '{payload}'\nexit 2\n", 0o755)
        try:
            result = self.run_work([{"unmet": POINT},
                                    {"unmet": POINT, "write": NOTE, "contents": POINT + "\n"}],
                                   [review(OPEN)], kind=kind)
            self.assertEqual(result["status"], "blocked", result)
        finally:
            fixture.write(preland, original, 0o755)
        roles = self.roles()
        result = self.flow(kind, dict(fixture.ARGS, kind=kind))
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual([entry["point"] for entry in result["forPlanner"]["openUnmet"]], [POINT])
        self.assertEqual(self.roles(), roles)

    def test_fix_restores_open_verdict_after_outside_failure(self):
        self.assert_resumed_open_verdict("fix")

    def test_area_restores_open_verdict_after_outside_failure(self):
        self.assert_resumed_open_verdict("area")

    def test_mixed_verdicts_send_holds_to_work_and_only_open_to_planner(self):
        result = self.run_work([{"unmet": POINT + "\n" + SECOND},
                                {"unmet": POINT + "\n" + SECOND, "write": NOTE, "contents": POINT + "\n"}, {}],
                               [review(OPEN, dict(HOLDS, number=2)), review()])
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual([entry["point"] for entry in result["forPlanner"]["openUnmet"]], [POINT])
        repair = [call["task"] for call in self.calls() if call["role"] == "implementer"][-1]
        self.assertIn("Goal unmet: " + SECOND, repair)
        self.assertIn(HOLDS["reason"], repair)
        self.assertNotIn("Goal unmet: " + POINT, repair)

    def test_implementer_repeats_held_point(self):
        result = self.run_work([{"unmet": POINT}] * 3, [review(HOLDS)])
        self.assertEqual(result["status"], "stuck", result)
        self.assertIn("Implementer: " + POINT, result["reason"])
        self.assertIn(HOLDS["reason"], result["reason"])
        self.assertEqual(self.roles(), ["implementer", "implementer", "reviewer", "implementer"])

    def test_reviewer_repeats_held_point_after_a_change(self):
        again = dict(HOLDS, reason="The next commit still leaves the required result wrong.")
        result = self.run_work([{"unmet": POINT}, {"unmet": POINT}, {}], [review(HOLDS), review(again)])
        self.assertEqual(result["status"], "stuck", result)
        self.assertIn(HOLDS["reason"], result["reason"])
        self.assertIn(again["reason"], result["reason"])
        self.assertEqual(self.roles(), ["implementer", "implementer", "reviewer", "implementer", "reviewer"])

    REPAIRABLE = dict(HOLDS, repairable=True, reason="Two values are left. Look at the rounding.")

    def test_a_repairable_point_goes_on_while_the_branch_changes(self):
        result = self.run_work([{"unmet": POINT}] * 6 + [{}],
                               [review(self.REPAIRABLE), review(self.REPAIRABLE), review()])
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(self.roles().count("reviewer"), 3)
        self.assertNotIn("openUnmet", result.get("forPlanner") or {})
        repairs = [call["task"] for call in self.calls() if call["role"] == "implementer"
                   and "Goal unmet: " + POINT in call["task"]]
        self.assertEqual(len(repairs), 2)
        self.assertIn(self.REPAIRABLE["reason"], repairs[0])

    def test_a_repairable_point_ends_after_four_repairs(self):
        result = self.run_work([{"unmet": POINT}] * 20, [review(self.REPAIRABLE)] * 9)
        self.assertEqual(result["status"], "stuck", result)
        self.assertIn(POINT, result["reason"])
        self.assertEqual(self.roles().count("reviewer"), 5)

    def test_a_repairable_point_ends_when_a_repair_changes_nothing(self):
        result = self.run_work([{"unmet": POINT}] * 2 + [{"unmet": POINT, "noWrite": True}] * 4,
                               [review(self.REPAIRABLE)] * 3)
        self.assertEqual(result["status"], "stuck", result)
        self.assertEqual(self.roles().count("reviewer"), 2)

    def test_a_point_no_longer_repairable_ends_the_run(self):
        result = self.run_work([{"unmet": POINT}] * 6, [review(self.REPAIRABLE), review(HOLDS)])
        self.assertEqual(result["status"], "stuck", result)
        self.assertIn("Reviewer again: " + HOLDS["reason"], result["reason"])

    def assert_refused(self, verdict):
        result = self.run_work([{"unmet": POINT}] * 2, [review(verdict)] * 2)
        self.assertEqual(result["status"], "stuck", result)
        self.assertRegex(result["reason"], "unmet verdict")

    def test_repairable_must_be_a_boolean(self):
        self.assert_refused(dict(HOLDS, repairable="yes"))

    def test_an_open_point_is_not_repairable(self):
        self.assert_refused(dict(OPEN, repairable=True))

    def test_a_checkpoint_keeps_whether_a_point_is_repairable(self):
        valid = self.load_script("harness/phase_resume.py").valid_unmet_decision
        held = dict(verdict="holds", reason=HOLDS["reason"])
        self.assertTrue(valid(held) and valid(dict(held, repairable=True)))
        self.assertFalse(valid(dict(held, repairable="yes")) or valid(dict(held, file=NOTE)))

    def test_missing_verdict_invalidates_review(self):
        report = {"unmet": POINT + "\n" + SECOND}
        result = self.run_work([report, report], [review(OPEN), review(OPEN)])
        self.assertEqual(result["status"], "stuck", result)
        self.assertIn("missing verdicts for unmet points [2]", result["reason"])
        self.assertEqual(self.roles(), ["implementer", "implementer", "reviewer", "reviewer"])

    def test_unmet_without_a_committed_change_stops(self):
        result = self.run_work([{"unmet": POINT, "noWrite": True}] * 2)
        self.assertEqual((result["status"], result["reason"]), ("stuck", POINT))
        self.assertEqual(self.roles(), ["implementer", "implementer"])

    def test_unmet_with_uncommitted_work_stops_even_after_a_commit(self):
        result = self.run_work([{"unmet": POINT}, {"unmet": POINT, "uncommitted": True}])
        self.assertEqual((result["status"], result["reason"]), ("stuck", POINT))
        self.assertEqual(self.roles(), ["implementer", "implementer"])

    def test_unmet_after_hook_refusal_stops_on_a_changed_branch(self):
        report = {"unmet": POINT, "hookRefusal": "current"}
        result = self.run_work([report, report])
        self.assertEqual(result["status"], "stuck", result)
        self.assertTrue(result["reason"].startswith(POINT + "\nHook rule: "), result)
        self.assertEqual(self.roles(), ["implementer", "implementer"])

    def test_unmet_after_a_refusal_of_form_alone_goes_to_the_reviewer(self):
        report = {"unmet": POINT, "hookRefusal": "form"}
        result = self.run_work([report, dict(report, noWrite=True), {"write": NOTE, "contents": POINT + "\n"}],
                               [review(OPEN), review()])
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(self.roles(), ["implementer", "implementer", "reviewer", "implementer", "reviewer"])
        self.assertNotIn("The hook refused a tool call", self.calls()[1]["task"])

    def test_unmet_after_hook_refusal_stays_ineligible_after_the_old_base_retry(self):
        report = {"unmet": POINT, "hookRefusal": "current"}
        result = self.run_work([dict(report, mainEdits=[["new-main.txt", "advanced\n"]]),
                                dict(report, noWrite=True), {"unmet": POINT, "noWrite": True}])
        self.assertEqual((result["status"], result["reason"]), ("stuck", POINT))
        self.assertEqual(self.roles(), ["implementer", "implementer", "implementer"])

    def test_app_unmet_stops_on_a_changed_branch(self):
        result = self.run_work([{"unmet": POINT}] * 2, kind="app")
        self.assertEqual((result["status"], result["reason"]), ("stuck", POINT))
        self.assertEqual(self.roles(), ["implementer", "implementer"])

    def test_unmet_with_a_failed_work_build_stops(self):
        fixture.write(Path(self.root, "Makefile"), "build:\n\t@test ! -f Sources/demo.txt\ncheck:\n\ttrue\n")
        fixture.git(self.root, "commit", "-qm", "fail build after Work", "--", "Makefile")
        result = self.run_work([{"unmet": POINT}] * 2)
        self.assertEqual(result["status"], "stuck", result)
        self.assertTrue(result["reason"].startswith(POINT + "\nWork build failed"), result)
        self.assertEqual(self.roles(), ["implementer", "implementer"])


if __name__ == "__main__":
    unittest.main()
