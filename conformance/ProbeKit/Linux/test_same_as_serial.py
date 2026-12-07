# SPDX-License-Identifier: Apache-2.0
"""Runs at once of a tree of many parts held to the serial runs of the same tree through changes of probes and of the package (README.md, "At once"), against the stand-ins of test_at_once.py.

Run by `tools/conform --selftest`, and so by `make check`.
"""
import os
import sys
import unittest

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import runner  # noqa: E402
import test_at_once as twins  # noqa: E402


class SameAsSerial(twins.Twins):
    """What a run at once settles is what the serial run of the same tree settles."""

    def test_a_tree_of_many_parts_is_settled_as_the_serial_run_settles_it_through_changes(self):
        self.both(self.probes)
        said = self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT))
        self.assertIn("built and run at most 3 at once", said)
        # Nothing changed: the list decides, in both.
        self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT))
        # One probe changed: the others found earlier are staged once more.
        self.both(lambda made: made.probe("Alpha/Two/broken", extra="// DOES_NOT_COMPILE\n// edited"))
        self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT))
        # The package changed: what needed it compiles now.
        self.both(lambda made: made.write("Sources/Api.swift", "// the API\n"))
        self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT))
        # The public probes alone, then both sets again, with the compiler naming one error at a time.
        self.both(lambda made: made.write("Sources/Api.swift", "// the API, edited\n"))
        self.run_both()
        self.both(lambda made: made.mode("gateway", "first-error"))
        self.both(lambda made: os.unlink(made.path("Sources", "Api.swift")))
        self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT))

if __name__ == "__main__":
    unittest.main()
