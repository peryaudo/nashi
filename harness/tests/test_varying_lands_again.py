#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0

import json
import unittest

import test_dispatch


ITEM = test_dispatch.ITEM


class VaryingLandingsTest(test_dispatch.FailureOriginFixture):
    def units(self, names):
        return [[[self.command, ITEM + "/" + name]] for name in names]

    def assert_blocked(self, result, bound, history):
        self.assertEqual(result["status"], "blocked", result)
        reason, units = result["reason"].split("; varying units by landing: ")
        self.assertEqual(reason, bound)
        self.assertEqual(json.loads(units), history)

    def test_three_unrelated_failures_retry_until_a_whole_check_passes(self):
        names = ["first", "second", "third"]
        result = self.run_reports([self.report([name]) for name in names])
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual([call["role"] for call in self.calls()], ["implementer", "reviewer"])
        log = (self.run_dir / "log").read_text()
        steps = [line.split("] ", 1)[1] for line in log.splitlines()
                 if "shell start [.] harness/preland-lints " in line
                 or "shell start [.] harness/land " in line]
        self.assertEqual(steps, [f"{command} {ITEM}" for command in
                                ("harness/preland-lints", "harness/land")] * 4)

    def test_nonadjacent_recurrence_blocks_on_third_landing(self):
        names = ["first", "second", "first"]
        history = self.units(names)
        result = self.run_reports([self.report([name]) for name in names])
        self.assert_blocked(result, "varying units repeated: " + json.dumps(history[0], separators=(",", ":")),
                            history)
        self.assertEqual([call["role"] for call in self.calls()], ["implementer", "reviewer"])

    def test_same_unnamed_build_error_repeats(self):
        unit = [self.build, "build failed"]
        report = test_dispatch.CheckSignatureTest.check([tuple(unit)])
        result = self.run_reports([report, report])
        self.assert_blocked(result, "varying units repeated: " + json.dumps([unit], separators=(",", ":")),
                            [[unit], [unit]])
        self.assertEqual([call["role"] for call in self.calls()], ["implementer", "reviewer"])

    def test_four_unrelated_failures_block(self):
        names = ["first", "second", "third", "fourth"]
        history = self.units(names)
        result = self.run_reports([self.report([name]) for name in names])
        self.assert_blocked(result, "only varying failures on four consecutive landings", history)
        self.assertEqual(result["forPlanner"]["failures"], {"main": [], "varying": sum(history, [])})
        self.assertEqual(len(result["varyingBases"]), 4)
        self.assertEqual([call["role"] for call in self.calls()], ["implementer", "reviewer"])

    def test_item_failure_resets_consecutive_count(self):
        names = ["first", "second", "third", "mine", "fourth", "fifth", "sixth"]
        result = self.run_reports([self.report([name]) for name in names], branch="mine")
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual([call["role"] for call in self.calls()], ["implementer", "reviewer"] * 2)

    def test_item_failure_preserves_recurrence_history(self):
        names = ["first", "mine", "first"]
        history = self.units(["first", "first"])
        result = self.run_reports([self.report([name]) for name in names], branch="mine")
        self.assert_blocked(result, "varying units repeated: " + json.dumps(history[0], separators=(",", ":")),
                            history)
        self.assertEqual([call["role"] for call in self.calls()], ["implementer", "reviewer"] * 2)


if __name__ == "__main__":
    unittest.main()
