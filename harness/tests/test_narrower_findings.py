# SPDX-License-Identifier: Apache-2.0
import json
import unittest

from test_role_handoffs import DISPUTE, FINDING, NEXT, HandoffSteps, classified, work


ITEM = "Foundation/Demo"
ARGS = dict(id=ITEM, milestone=4, goal="Observe the callback with at most two new probes.", kind="fix")
FIRST = "Recorded the callback count."
NARROWER = "Recorded the callback result."
REFUSAL = "The goal's probe count is used up."
REWORDED = "Observe the value yielded by the callback."
REPEAT = work(raisedAgain=[1], raisedAgainReasons=[DISPUTE])


def recording(summary):
    return work(summary, areas=[ITEM])


class RecordingSteps(HandoffSteps):
    kept = False

    def __init__(self, implementers, authors, *, golden=True, lands=(), dispute_number=1):
        super().__init__(implementers, authors, [{"findings": []}, classified("wrong-result", number=dispute_number)], lands)
        self.golden = golden
        self.tip = 0
        self.saved_goldens = []

    def branch_tip(self, directory):
        return self.tip

    def changed_probe_areas(self, directory, before, areas):
        return areas if before < self.tip else []

    def new_probe_goldens(self, directory, after, areas):
        return any(tip > after and area in areas for tip, area in self.saved_goldens)

    def kept_branch(self, slug):
        return self.kept

    def answer(self, role, prompt):
        answer = super().answer(role, prompt)
        if answer.get("areas"):
            self.tip += 1
        return answer

    def command(self, directory, command):
        if command.startswith("harness/oracle-request --area "):
            return dict(exit=0, json='{"id":"job","results":"results"}', tail="")
        if command.startswith("../../harness/commit-goldens ") and self.golden:
            self.tip += 1
            self.saved_goldens.append((self.tip, command.split()[2]))
        return super().command(directory, command)


class NarrowerFindings(unittest.TestCase):
    def run_steps(self, steps):
        run = steps.run(ARGS)
        self.authors = [event["prompt"] for event in run["events"] if event["type"] == "nashi-probe-author"]
        return run["result"]

    def test_a_narrower_probe_settles_the_finding(self):
        steps = RecordingSteps([work(probeFindings=[FINDING]), REPEAT, work()],
                               [recording(FIRST), recording(NARROWER)])
        result = self.run_steps(steps)
        self.assertEqual(result["status"], "landed", result)
        _, retry = self.authors
        for text in (FINDING, DISPUTE, FIRST, "Within the goal's probe count"):
            self.assertIn(text, retry)
        self.assertEqual([area for _, area in steps.saved_goldens], [ITEM, ITEM])

    def test_a_count_refusal_on_the_additional_round_is_a_dispute(self):
        steps = RecordingSteps([work(probeFindings=[FINDING]), REPEAT, work()],
                               [recording(FIRST), work(REFUSAL, declinedForCount=[dict(number=2, probes=2)])])
        result = self.run_steps(steps)
        self.assertEqual(result["status"], "stuck", result)
        self.assertEqual(len(self.authors), 2)
        self.assertIn(f"{FINDING}\n{DISPUTE}\nProbe author's answer:\n{FIRST}\n"
                      f"Probe author's additional answer:\n{REFUSAL}", result["reason"])

    def test_a_second_repeat_of_a_reworded_finding_is_a_dispute(self):
        steps = RecordingSteps(
            [work(probeFindings=[FINDING]), work(probeFindings=[REWORDED]),
             work(raisedAgain=[3], raisedAgainReasons=[DISPUTE])],
            [recording(FIRST), work("Same finding.", alreadyAnswered=[1], alreadyAnsweredCurrent=[2]),
             recording(NARROWER)], dispute_number=3)
        result = self.run_steps(steps)
        self.assertEqual(result["status"], "stuck", result)
        self.assertEqual(len(self.authors), 3)
        self.assertIn(REWORDED, self.authors[-1])
        self.assertIn(FIRST, self.authors[-1])
        self.assertIn(NARROWER, result["reason"])

    def test_a_repeat_without_a_committed_golden_is_a_dispute(self):
        steps = RecordingSteps([work(probeFindings=[FINDING]), REPEAT], [recording(FIRST)], golden=False)
        result = self.run_steps(steps)
        self.assertEqual(result["status"], "stuck", result)
        self.assertEqual(len(self.authors), 1)
        self.assertIn(f"{FINDING}\n{DISPUTE}\nProbe author's answer:\n{FIRST}", result["reason"])

    def test_a_new_finding_and_an_additional_round_have_separate_answers(self):
        steps = RecordingSteps([work(probeFindings=[FINDING]), dict(REPEAT, probeFindings=[NEXT]), work()],
                               [recording(FIRST), work("Answered the new finding."), recording(NARROWER)])
        result = self.run_steps(steps)
        self.assertEqual(result["status"], "landed", result)
        _, new, retry = self.authors
        self.assertEqual(json.loads(new.splitlines()[1]), [NEXT])
        self.assertEqual(json.loads(retry.splitlines()[1]), [FINDING])

    def test_a_kept_branch_can_use_the_round_after_its_original_recording(self):
        steps = RecordingSteps([work(probeFindings=[FINDING]), work()], [recording(FIRST)],
                               lands=[dict(status="waiting-for-oracle", phases=dict(oracle_waiting=True))])
        result = self.run_steps(steps)
        self.assertEqual(result["status"], "waiting-for-oracle", result)
        later = RecordingSteps([REPEAT, work()], [recording(NARROWER)])
        later.kept = True
        later.probe_recordings = steps.probe_recordings
        result = self.run_steps(later)
        self.assertEqual(result["status"], "landed", result)
        retry, = self.authors
        self.assertIn(FIRST, retry)
        self.assertIn(DISPUTE, retry)

    def test_a_kept_branch_remembers_that_the_additional_round_was_used(self):
        steps = RecordingSteps([work(probeFindings=[FINDING]), REPEAT, work()],
                               [recording(FIRST), recording(NARROWER)],
                               lands=[dict(status="waiting-for-oracle", phases=dict(oracle_waiting=True))])
        result = self.run_steps(steps)
        self.assertEqual(result["status"], "waiting-for-oracle", result)
        later = RecordingSteps([work(raisedAgain=[2], raisedAgainReasons=[DISPUTE])], [], dispute_number=2)
        later.kept = True
        later.probe_recordings = steps.probe_recordings
        result = self.run_steps(later)
        self.assertEqual(result["status"], "stuck", result)
        self.assertEqual(self.authors, [])
        self.assertIn(NARROWER, result["reason"])


if __name__ == "__main__":
    unittest.main()
