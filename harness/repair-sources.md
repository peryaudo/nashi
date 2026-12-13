<!-- SPDX-License-Identifier: Apache-2.0 -->
# Repair sources, version 1

After `tools/conform --goldens` exits 1, `harness/flows/fix.js` runs
`../../harness/repair-sources` without arguments in the item worktree.
The command uses the same `judge.without_golden` as the check. It writes
one line per missing probe, then exits 0.

```
<key> <label>
```

The key is the lowercase hexadecimal SHA-256 of the probe id, one NUL byte
and the full lowercase hexadecimal Git blob id of the source in HEAD.
The label after the single space is the public probe id (`Module/Area/name`)
or just `Module/Area` for a holdout probe. No holdout name leaves the command.
The flow compares keys only across a single repair (ADR-0115).

An invalid invocation, an unreadable tree, no missing probes or a missing
committed source gives a diagnostic on stderr, no stdout and a nonzero exit.
The flow also rejects empty or malformed output and repeated keys.
`harness/tests/test_oracle_goldens.py` exercises both sides.
