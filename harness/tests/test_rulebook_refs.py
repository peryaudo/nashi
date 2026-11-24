#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests that RULEBOOK.md cites the steps of harness/CYCLE.md by their real numbers, run by `make check`.

A rule that sends its reader to a numbered step of the cycle procedure is wrong as soon as the number
names another step. The step that holds the procedure and the bound of a harness/merge-request refusal
is found in harness/CYCLE.md by its content, never by a number written here, so renumbering the steps
there fails these tests until the rule follows.
"""
import os
import re
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
# A citation and all the numbers it lists: "step 7", "steps 7 and 5", "steps 5, 6 and 7", "step 7-9".
CITATION = re.compile(r"`harness/CYCLE\.md`\s+steps?\s+(\d+(?:(?:\s*(?:,|-|\u2013|\band\b|\bor\b|\bto\b|\bthrough\b))+\s*\d+)*)")
# What the step R53 cites must contain: the status, the way to submit again, and the bound.
REFUSAL_PROCEDURE = ("harness/merge-request --json", "last three merge-log lines", "stop retrying")


def read(*parts):
    with open(os.path.join(ROOT, *parts), encoding="utf-8") as f:
        return f.read()


def steps(cycle):
    """The numbered steps of the cycle procedure as {number: text}; fails unless they count 1, 2, 3, ..."""
    found = [(int(m.group(1)), m.start()) for m in re.finditer(r"(?m)^(\d+)\. ", cycle)]
    numbers = [number for number, _ in found]
    if not numbers or numbers != list(range(1, len(numbers) + 1)):
        raise ValueError("the steps of harness/CYCLE.md are not numbered 1, 2, 3, ...: %r" % numbers)
    ends = [start for _, start in found[1:]] + [len(cycle)]
    return {number: cycle[start:end] for (number, start), end in zip(found, ends)}


def refusal_step(cycle):
    """The number of the one step that has an entry for the status `refused`."""
    holding = [number for number, text in steps(cycle).items() if re.search(r"(?m)^   - `refused` ", text)]
    if len(holding) != 1:
        raise ValueError("expected one step of harness/CYCLE.md with an entry for `refused`, found %r" % holding)
    return holding[0]


def rule(rulebook, name):
    """The one line of the rulebook that states the rule."""
    lines = [line for line in rulebook.splitlines() if line.startswith("- %s. " % name)]
    if len(lines) != 1:
        raise ValueError("expected one line for %s in RULEBOOK.md, found %d" % (name, len(lines)))
    return lines[0]


def cited_steps(text):
    """Every step number the citations in the text name, in order, as strings."""
    return [number for listed in CITATION.findall(text) for number in re.findall(r"\d+", listed)]


def problems(rulebook, cycle):
    """What is wrong with the rulebook's citations of cycle steps; empty when nothing is."""
    known = steps(cycle)
    wrong = ["RULEBOOK.md cites harness/CYCLE.md step %s, which does not exist" % number
             for number in cited_steps(rulebook) if int(number) not in known]
    cited = cited_steps(rule(rulebook, "R53"))
    target = refusal_step(cycle)
    if cited != [str(target)]:
        wrong.append("R53 cites harness/CYCLE.md step(s) %r for a merge-request refusal; that procedure is step %d"
                     % (cited, target))
    return wrong


class RulebookCycleStepTest(unittest.TestCase):
    def setUp(self):
        self.rulebook = read("RULEBOOK.md")
        self.cycle = read("harness", "CYCLE.md")

    def test_every_cited_step_exists_and_r53_cites_the_refusal_step(self):
        self.assertEqual(problems(self.rulebook, self.cycle), [])

    def test_r53_cites_a_step_for_the_refusal_it_names(self):
        r53 = rule(self.rulebook, "R53")
        self.assertIn("a refusal by `harness/merge-request`", r53)
        self.assertEqual(len(cited_steps(r53)), 1)

    def test_the_cited_step_holds_the_procedure_and_the_bound(self):
        number = int(cited_steps(rule(self.rulebook, "R53"))[0])
        entry = re.search(r"(?ms)^   - `refused` .*?(?=^   - )", steps(self.cycle)[number])
        self.assertIsNotNone(entry)
        text = " ".join(entry.group(0).split())
        for phrase in REFUSAL_PROCEDURE:
            self.assertIn(phrase, text)

    def test_a_citation_of_another_existing_step_is_reported(self):
        target = refusal_step(self.cycle)
        for other in steps(self.cycle):
            if other == target:
                continue
            moved = self.rulebook.replace(rule(self.rulebook, "R53"),
                                          CITATION.sub("`harness/CYCLE.md` step %d" % other, rule(self.rulebook, "R53")))
            self.assertNotEqual(moved, self.rulebook)
            found = problems(moved, self.cycle)
            self.assertEqual(len(found), 1, other)
            self.assertIn("R53 cites", found[0])

    def test_a_citation_of_a_missing_step_is_reported(self):
        missing = len(steps(self.cycle)) + 1
        added = self.rulebook + "- R999. See `harness/CYCLE.md` step %d.\n" % missing
        self.assertEqual(problems(added, self.cycle),
                         ["RULEBOOK.md cites harness/CYCLE.md step %d, which does not exist" % missing])

    def test_r53_without_a_citation_or_with_two_is_reported(self):
        r53 = rule(self.rulebook, "R53")
        target = refusal_step(self.cycle)
        other = 1 if target != 1 else 2
        expected = "R53 cites harness/CYCLE.md step(s) %%r for a merge-request refusal; that procedure is step %d" % target
        none = self.rulebook.replace(r53, CITATION.sub("the cycle procedure", r53))
        self.assertNotEqual(none, self.rulebook)
        self.assertEqual(problems(none, self.cycle), [expected % []])
        two = self.rulebook.replace(r53, r53 + " See also `harness/CYCLE.md` step %d." % other)
        self.assertEqual(problems(two, self.cycle), [expected % [str(target), str(other)]])

    def test_r53_citing_the_refusal_step_among_several_is_reported(self):
        r53 = rule(self.rulebook, "R53")
        target = refusal_step(self.cycle)
        other = 1 if target != 1 else 2
        missing = len(steps(self.cycle)) + 1
        expected = "R53 cites harness/CYCLE.md step(s) %%r for a merge-request refusal; that procedure is step %d" % target
        absent = "RULEBOOK.md cites harness/CYCLE.md step %d, which does not exist" % missing
        cases = [
            ("steps %d and %d" % (target, other), [target, other], []),
            ("steps %d and %d" % (other, target), [other, target], []),
            ("steps %d, %d and %d" % (target, other, target), [target, other, target], []),
            ("steps %d or %d" % (target, other), [target, other], []),
            ("steps %d and %d" % (target, missing), [target, missing], [absent]),
            ("step %d-%d" % (target, missing), [target, missing], [absent]),
            ("steps %d to %d" % (target, missing), [target, missing], [absent]),
        ]
        for wording, numbers, before in cases:
            plural = self.rulebook.replace(r53, CITATION.sub("`harness/CYCLE.md` " + wording, r53))
            self.assertNotEqual(plural, self.rulebook, wording)
            self.assertIn("`harness/CYCLE.md` " + wording + " (", plural, wording)
            self.assertEqual(problems(plural, self.cycle), before + [expected % [str(n) for n in numbers]], wording)

    def test_renumbered_steps_move_the_target(self):
        target = refusal_step(self.cycle)
        shifted = "0. An added first step.\n" + self.cycle
        with self.assertRaises(ValueError):
            steps(shifted)
        renumbered = re.sub(r"(?m)^(\d+)\. ", lambda m: "%d. " % (int(m.group(1)) + 1), self.cycle)
        renumbered = "1. An added first step.\n" + renumbered
        self.assertEqual(refusal_step(renumbered), target + 1)
        found = problems(self.rulebook, renumbered)
        self.assertEqual(len(found), 1)
        self.assertIn("that procedure is step %d" % (target + 1), found[0])

    def test_a_cycle_without_one_refusal_step_is_an_error(self):
        without = self.cycle.replace("   - `refused` ", "   - `declined` ")
        self.assertNotEqual(without, self.cycle)
        with self.assertRaises(ValueError):
            problems(self.rulebook, without)

    def test_a_missing_or_duplicated_rule_is_an_error(self):
        r53 = rule(self.rulebook, "R53")
        with self.assertRaises(ValueError):
            problems(self.rulebook.replace(r53, ""), self.cycle)
        with self.assertRaises(ValueError):
            problems(self.rulebook + r53 + "\n", self.cycle)


if __name__ == "__main__":
    unittest.main()
