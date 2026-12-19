<!-- SPDX-License-Identifier: Apache-2.0 -->
# Repair sources, version 2

After `tools/conform --goldens` exits 1, `harness/flows/fix.py` runs
`../../harness/repair-sources` without arguments in the item worktree.
The command uses the same `judge.without_golden` as the check. It writes
one line per missing probe, then exits 0.

```
<key> <label>
```

The key is the lowercase hexadecimal SHA-256 of the following three ASCII
fields in order, joined by single NUL bytes.

1. The full probe id (`Module/Area/name`).
2. The Git tree id of `HEAD:conformance/probes/Module/Area`.
3. The Git tree id of `HEAD:conformance/holdout/Module/Area`.

Use the full lowercase hexadecimal tree id or an empty field for an absent
directory. Each tree covers every committed file under that directory.
Staged and working tree edits do not affect these ids.

The label after the single space is the public probe id (`Module/Area/name`)
or just `Module/Area` for a holdout probe. No holdout name leaves the command.
Each report goes to a fresh probe author with the latest oracle results.
When a key repeats across one repair, the next author gets its label
and must change the probe, discard it where allowed, or explain why
neither is possible. The flow stops when a key persists across two
consecutive repairs. There is no limit on repair rounds (ADR-0122).

For a repeated-failure oracle stop (oracle/README.md, "Result"), the flow
already has the failing probe identities from the result. It compares the
same two committed area trees with Git between requests and tracks repeated
identities only while both trees are unchanged. The warning and stop rules
are the same as for missing goldens. An identity that fails again after a
committed tree change starts a new repair history.

An invalid invocation, an unreadable tree, no missing probes or a missing
regular source file in HEAD gives a diagnostic on stderr, no stdout and a
nonzero exit. The flow also rejects empty or malformed output, repeated
keys and repeated public ids.
`harness/tests/test_oracle_goldens.py` exercises both sides.
