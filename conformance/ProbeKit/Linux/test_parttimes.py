# SPDX-License-Identifier: Apache-2.0
"""Tests of the times of a run's parts (README.md, "Times"): parttimes.py by itself, and the
lines a run prints of them, against the stand-ins of test_at_once.py.

Run by `tools/conform --selftest`, and so by `make check`.
"""
import io
import os
import re
import shutil
import sys
import tempfile
import unittest
import unittest.mock

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import parttimes  # noqa: E402
import runner  # noqa: E402
import test_at_once as at_once  # noqa: E402

LINE = re.compile(r"conform: time: toolchain part (\d+) \((\w+), (\d+) public probes\) from (\d+) to (\d+) s: (\d+) builds? \d+ s with "
                  r"[\d.]+ processors, (\d+) launch(?:es)? \d+ s with [\d.]+, other \d+ s\Z")


class Alone(unittest.TestCase):
    def test_a_build_without_cpu_seconds_counts_none_and_a_number_counts(self):
        self.assertEqual(parttimes.build_cpu({}), 0.0)
        self.assertEqual(parttimes.build_cpu({"cpu_seconds": 3}), 3.0)

    def test_cpu_seconds_that_are_no_number_of_seconds_are_refused(self):
        for value in (float("nan"), float("inf"), -1, "3", True, None):
            with self.subTest(value=value), self.assertRaises(ValueError):
                parttimes.build_cpu({"cpu_seconds": value})

    def test_a_process_is_charged_its_processor_time_and_a_gone_one_none(self):
        while os.times().user < 0.05:
            pass
        self.assertGreater(parttimes.process_cpu(os.getpid()), 0.0)
        self.assertEqual(parttimes.process_cpu(2 ** 30), 0.0)

    def test_the_lines_say_what_a_part_took_and_how_many_processors_were_busy(self):
        late, early = parttimes.Part("target", 0, "Beta", 4, 30.0), parttimes.Part("toolchain", 1, "Alpha", 2, 10.0)
        early.build(10.0, 40.0)
        early.launch(20.0, 10.0)
        early.ended, late.ended = 45.0, 50.0
        late.launch(5.0, 0.0)
        self.assertEqual([parttimes.line(part, 10.0) for part in (early, late)], [
            "conform: time: toolchain part 2 (Alpha, 2 public probes) from 0 to 35 s: 1 build 10 s with 4.0 processors, "
            "1 launch 20 s with 0.5, other 5 s",
            "conform: time: target part 1 (Beta, 4 public probes) from 20 to 40 s: 0 builds 0 s with 0.0 processors, "
            "1 launch 5 s with 0.0, other 15 s"])
        self.assertEqual(parttimes.summary([late, early], 10.0, 60.0, 4),
                         "conform: time: 2 parts ended at 50 s; they kept 1.0 of 4 processors busy (25%)")


class Order(unittest.TestCase):
    def shared(self):
        directory = tempfile.mkdtemp(prefix="nashi-times-")
        self.addCleanup(shutil.rmtree, directory, True)
        return runner.Shared(directory, "target")

    def order(self, shared, sizes):
        made = at_once.tree(self)
        one = at_once.new_runner(made, True)
        one.shared = shared
        parts = [(name, [None] * size) for name, size in sizes]
        return [parts[index][0] for index in one.longest_first(parts)]

    def test_the_parts_without_a_time_go_first_by_probes_and_the_others_by_their_time(self):
        shared = self.shared()
        shared.keep_times({"A/Short": 2.0, "A/Long": 90.0})
        self.assertEqual(self.order(shared, [("A/Short", 9), ("A/Few", 1), ("A/Long", 1), ("A/Many", 5)]),
                         ["A/Many", "A/Few", "A/Long", "A/Short"])

    def test_without_a_record_the_parts_go_by_their_probes(self):
        self.assertEqual(self.order(None, [("A/One", 1), ("A/Three", 3), ("A/Two", 2)]), ["A/Three", "A/Two", "A/One"])

    def test_a_later_time_replaces_an_earlier_one_and_the_others_stay(self):
        shared = self.shared()
        shared.keep_times({"A/One": 5.0, "A/Two": 6.0})
        shared.keep_times({"A/One": 7.0})
        self.assertEqual(shared.times(), {"A/One": 7.0, "A/Two": 6.0})

    def test_a_record_that_is_not_in_its_format_is_said_and_ignored(self):
        for text in ("{not json", '{"format": 1, "seconds": {"A/One": -1}}', '{"format": 1, "seconds": {"A/One": "3"}}',
                     '{"format": 2, "seconds": {}}', '{"format": 1, "seconds": {"A/One": NaN}}'):
            with self.subTest(text=text):
                shared = self.shared()
                with open(shared.times_path, "w") as f:
                    f.write(text)
                errors = io.StringIO()
                with unittest.mock.patch("sys.stderr", errors):
                    self.assertEqual(shared.times(), {})
                self.assertIn("it is ignored and written again", errors.getvalue())


class OfARun(unittest.TestCase):
    def test_a_run_prints_every_part_with_its_builds_and_launches_and_names_no_probe(self):
        made = at_once.tree(self)
        for module in ("Alpha", "Beta"):
            made.probe("%s/One/fine" % module)
            made.probe("%s/Three/%s" % (module, at_once.stand.SECRET), held=True)
        errors = io.StringIO()
        one = at_once.new_runner(made, True)
        with unittest.mock.patch("sys.stderr", errors):
            one.run(kinds=("public", "holdout")).close()
        printed = [line for line in errors.getvalue().splitlines() if line.startswith("conform: time: ")]
        parts = [LINE.match(line) for line in printed[:-1]]
        self.assertTrue(all(parts), printed)
        self.assertEqual(sorted((part[2], part[3]) for part in parts), [("Alpha", "1"), ("Beta", "1")])
        for part in parts:
            self.assertGreaterEqual(int(part[6]), 1)
            self.assertGreaterEqual(int(part[7]), 1)
        self.assertRegex(printed[-1], r"\Aconform: time: 2 parts ended at \d+ s; they kept [\d.]+ of \d+ processors busy")
        for word in (at_once.stand.SECRET, "fine", "held"):
            self.assertNotIn(word, "\n".join(printed))

    def test_each_build_counts_only_its_own_public_probes_left_out(self):
        made = at_once.tree(self, part_probes=4)
        for module in ("Alpha", "Beta"):
            made.probe(module + "/One/fine")
            made.probe(module + "/One/broken", extra="// DOES_NOT_COMPILE")
            made.probe(module + "/One/held_broken", held=True, extra="// DOES_NOT_COMPILE")
        errors = io.StringIO()
        with unittest.mock.patch("sys.stderr", errors):
            at_once.new_runner(made, True).run(kinds=("public", "holdout")).close()
        builds = [line for line in errors.getvalue().splitlines() if line.startswith("conform: part-build:")]
        for module in ("Alpha", "Beta"):
            part = [line for line in builds if "(%s)" % module in line]
            self.assertEqual(len(part), 2, part)
            self.assertIn("without 0 probes, failed", part[0])
            self.assertIn("without 1 probes, built", part[1])

    def test_no_more_parts_compile_at_once_than_the_pool_has_builders(self):
        made = at_once.tree(self)
        for module in ("Alpha", "Beta", "Gamma", "Delta"):
            made.probe("%s/One/fine" % module)
        made.write("gateway.sleep", "0.3")
        one = at_once.new_runner(made, True)
        one.pool = runner.Pool(made.root, 4, 1)
        with unittest.mock.patch("sys.stderr", io.StringIO()):
            one.run().close()
        begun = [line for line in at_once.lines(made, "slots.log") if line[0] == "begin"]
        self.assertEqual((len(begun), max(len(line[3]) for line in begun)), (4, 1))


if __name__ == "__main__":
    unittest.main()
