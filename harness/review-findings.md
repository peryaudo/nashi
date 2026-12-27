<!-- SPDX-License-Identifier: Apache-2.0 -->
# The review findings file, version 5

The contract (`.claude/agents/nashi-implementer.md` R51) between `harness/flows/fix.py`, the
`nashi-reviewer` it starts, and `harness/findings-holdout`, which the flow runs before any
must-fix finding is handed on (PROMPT.md §7.4). `harness/tests/test_findings_holdout.py` holds both sides
to the example below. The version rises with every incompatible change of this file, in the same
unit of work as the code that follows it. Version 5 separates a mismatch and a missing file
into exit statuses 4 and 5. Version 4 gives a file refused for its content the exit
status 3. Version 3 orders keys by UTF-16 code units (version 2
left the order of keys unstated, and the two sides differed for keys above U+FFFF).

## The file

`conformance/holdout/.review-findings.json` of the item worktree. It lies below the holdout, so
the hook keeps it from implementers, and `harness/item start` lists it in the repository's own
exclude file (`info/exclude` of the common git directory), which every worktree reads whatever its
branch holds, so `git status` shows it in none and no commit takes it. The reviewer, before it
answers, removes what an earlier review left there (`rm -f` of that one path) and then writes the
file in one call of its Write tool, never through a shell command, so no command line grows with
the findings. The hook refuses every Write of the reviewer but one of this file in an item worktree
that exists (`.worktrees/<slug>/.git` is there), and every Edit, MultiEdit and NotebookEdit of the reviewer;
the reviewer's shell commands it holds only to the rules of every agent and every Fable role (no
build, test or oracle request), so that the reviewer writes nothing else by them is a rule of its
definition (`.claude/agents/nashi-reviewer.md`), not of the hook. The file
is one JSON array, UTF-8, of exactly the finding objects of the reviewer's answer, in the same
order, with the same keys and values.

The separate `unmetVerdicts` field of a review answer is specified in
[item result](item-result.md#unmet-work-and-open-goal-points-adr-0151-adr-0167-and-adr-0404).
Only the ordinary `findings` array goes in this file. A corrected answer can also carry a
`withdrawals` array. Each entry holds the exact earlier `finding` object and a one-line
`reason` explaining its withdrawal. The flow consumes withdrawals during validation.

A finding may hold `gaps`, a string `docs/known-gaps/<Module>/<Area>.md`: the reviewer's mark, in a
closed probe set (PROMPT.md §7.6, "Bound of the review"), of a finding that would need a new probe or
an oracle request the flow cannot make. The flows treat such a finding as not must-fix. It comes with
`gap`, a non-blank string: a public statement of the behavior left unverified, without holdout names,
source or values.

A finding may hold `repeated`, a boolean: the reviewer's mark of a finding raised and answered before
with no new golden, test result or changed line that bears on it. The fix flow has it classed as
[item result](item-result.md) states.

A finding may hold `declined`, an integer: the number of a probe finding, listed in the reviewer's
task as declined for want of an allowance, that the finding raises again
([item result](item-result.md)). It is must-fix and holds no `gaps`.

## The gaps record

When the set is closed and a finding holds `gaps`, the flow runs
`../../harness/findings-holdout <digest> --record-gaps <milestone>` in the item worktree. It checks
the file and digest as below, and appends one line for each such finding to the named gaps file:
`- Review finding open, not verified against the oracle: ` followed by the finding's file, line and
`gap`, on one line. The `problem` text is never written, since it may quote a holdout probe. A
finding that names a holdout probe is recorded as `- A review finding is open, not verified against
the oracle`, without its file and line and with no word that it names one, and a `gap` that itself
names one is left out. A line already there is not added again. A new file starts with the SPDX
comment and `# <Module>/<Area>`.
It commits those files, prints `{"digest": "<16 hex>", "paths": [...]}` and exits 0, or exits 2 with
a diagnostic. File failures use the statuses below.

## The command

`../../harness/findings-holdout <digest>`, run by the flow in the item worktree, where
`<digest>` is the digest (below) of the findings of the reviewer's answer: 16 lowercase hex
digits, so the command has the same short length whatever the findings hold.

## The answer

The script prints one JSON line `{"count": <n>, "holdout": [<i>, ...], "digest": "<16 hex>"}`:
the number of findings in the file, the index in the file of each that names a holdout probe, and
the digest of the findings it read. It exits 3 on a file it refuses for its content, including
files over 8 MiB, invalid UTF-8 or JSON, duplicate keys, a shape other than an array of objects,
and excessive nesting. It exits 4 when the digest differs. In that case stdout contains only a
JSON object with a `fingerprints` array, the sorted distinct SHA-256 hashes of the canonical
JSON for each finding object encoded in UTF-8 (using surrogatepass for lone surrogates).
It exits 5 when the findings file is missing. All other failures exit 2, including invalid
arguments and nonregular files. The script does not follow a symlink. Failure diagnostics for
the findings file quote no contents.

## Rewriting a review

The flow validates every ordinary review, including an empty findings array. Exit 3 makes
the answer invalid and uses the ordinary invalid-answer retry (see `harness/agent-step.md`).
Exit 4 or 5 gives the same reviewer session up to two chances to rewrite the findings file
and answer from it. The correction prompt gives the diagnostic without quoting findings.
A corrected answer must carry forward every finding from the earlier files and answers
or explain each withdrawal. An intervening invalid answer keeps the reviewer session and
does not erase findings from that attempt. Omitting an earlier finding without an explanation uses one
of the same retries. Only the final accepted findings are passed to the workers, gaps
recorder, or review history. A third reconciliation failure ends the item in Review.
Failures of the checking machinery end the step immediately.

## The digest

The canonical text of an array of findings is its JSON with the keys of every object sorted by
their UTF-16 code units (as JavaScript's `sort()` orders strings), no space between tokens, and no
`\u` escape but those JSON requires (control characters below U+0020 other than `\b \t \n \f \r`, written with lowercase hex digits). The digest is FNV-1a 64 (offset
basis `cbf29ce484222325`, prime `100000001b3`) over the UTF-16 code units of that text, each unit
taken whole, written as 16 lowercase hex digits.

`fix.py` gives the script the digest of the reviewer's answer and takes its answer only when it
exits 0, `count` is the number of findings of that answer, every index is one of them, and
`digest` is the one it gave. A malformed success report ends the run with a checker diagnostic.
The indexes
then mean the same findings on both sides, and the must-fix findings routed are among those checked.

## Example

The findings `[{"where":"code","problem":"é\n","mustFix":true,"line":3,"file":"a.swift"}]` have
the canonical text `[{"file":"a.swift","line":3,"mustFix":true,"problem":"é\n","where":"code"}]`
(with `\n` the two characters backslash and `n`) and the digest `3abceabaa035ac80`.
