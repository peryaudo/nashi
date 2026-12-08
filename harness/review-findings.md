<!-- SPDX-License-Identifier: Apache-2.0 -->
# The review findings file, version 1

The contract (RULEBOOK R51) between `.claude/workflows/fix.js`, the `nashi-reviewer` it starts,
and `harness/findings-holdout`, which the runner runs before any must-fix finding is handed on
(PROMPT.md §7.4, ADR-0076, ADR-0078). `harness/tests/test_findings_holdout.py` holds both sides
to the example below. The version rises with every incompatible change of this file, in the same
unit of work as the code that follows it.

## The file

`conformance/holdout/.review-findings.json` of the item worktree. It lies below the holdout, so
the hook keeps it from implementers, and `.gitignore` keeps it from every commit. The reviewer
writes it, replacing what an earlier review left, before it answers: one JSON array, UTF-8, of
exactly the finding objects of its answer, in the same order, with the same keys and values. The
runner's command is fixed and carries no findings: `../../harness/findings-holdout`, run in the
item worktree.

## The answer

The script prints one JSON line `{"count": <n>, "holdout": [<i>, ...], "digest": "<16 hex>"}`:
the number of findings in the file, the index in the file of each that names a holdout probe, and
the digest of the findings it read. It exits 2 on any file it cannot read as such an array.

## The digest

The canonical text of an array of findings is its JSON with the keys of every object sorted, no
space between tokens, and no `\u` escape but those JSON requires (control characters below U+0020
other than `\b \t \n \f \r`, written with lowercase hex digits). The digest is FNV-1a 64 (offset
basis `cbf29ce484222325`, prime `100000001b3`) over the UTF-16 code units of that text, each unit
taken whole, written as 16 lowercase hex digits.

`fix.js` takes the script's answer only when `count` is the number of findings of the reviewer's
answer, every index is one of them, and `digest` is the digest it computes of that answer; any
other outcome, a stale or rewritten file among them, ends the run stuck. The indexes then mean the
same findings on both sides, and the must-fix findings routed are among those checked.

## Example

The findings `[{"where":"code","problem":"é\n","line":3}]` have the canonical text
`[{"line":3,"problem":"é\n","where":"code"}]` (with `\n` the two characters backslash and `n`)
and the digest `d489dcbe95765522`.
