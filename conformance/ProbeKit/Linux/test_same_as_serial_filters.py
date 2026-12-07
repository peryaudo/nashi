# SPDX-License-Identifier: Apache-2.0
"""Runs at once whose compiler names some errors, with probes built apart, under a filter and of some modules, held to the serial runs of the same tree (README.md, "At once"), against the stand-ins of test_at_once.py.

Run by `tools/conform --selftest`, and so by `make check`.
"""
import os
import sys
import unittest

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import runner  # noqa: E402
import test_at_once as twins  # noqa: E402


class SameAsSerialFilters(twins.Twins):
    """The same, for the compiler naming few errors, probes built apart, a filter, and modules."""

    def test_the_compiler_naming_some_errors_and_probes_built_apart_are_settled_as_serially(self):
        # The stand-in in this mode names no error of a row of the table.
        self.options = {"apart_from": 1}
        self.both(lambda made: self.probes(made, rows=False))
        self.both(lambda made: made.mode("gateway", "waves 2"))
        self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT))
        # Every probe found on the package is tried again, more than `apart_from` of them in a part.
        self.both(lambda made: made.write("Sources/Other.swift", "// another file of the package\n"))
        self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT))
        self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT))

    def test_runs_under_a_filter_and_of_some_modules_are_settled_as_serially(self):
        self.both(self.probes)
        self.run_both(prefix="Beta")
        self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT), modules=["Gamma"])
        self.both(lambda made: made.probe("Delta/One/fine", extra="// DOES_NOT_COMPILE"))
        self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT))

if __name__ == "__main__":
    unittest.main()
