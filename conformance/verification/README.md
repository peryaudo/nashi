<!-- SPDX-License-Identifier: Apache-2.0 -->
# Verification of the judges

PROMPT.md §9.1 (M1) asks that the judges be verified before anything is built on their verdicts:

- (a) all probes match across 3 runs on the Mac,
- (b) 10 kinds of deliberately broken implementations are all detected as `FAIL`,
- (c) a deliberately broken probe is detected as a ratchet violation.

`verify.py` proves the three on the tree as it is, with the probes, the goldens, and the Linux
results of the run that has just been made. `test_verify.py` tests the proof itself.

```
tools/conform --verify-judges     # builds and runs every probe, then (a), (b), (c); exit 0 only if all hold
tools/conform --ratchet           # make check: the ratchet, then the same, of which (b) and (c) decide
```

Exit statuses are those of `tools/conform`, and 4 when the verification could not be carried out
(the command gave no verdict, something is in the way of its directory), which is a verdict on
no judge. `--json` adds `"verification"` to the report: `ok`, `strict`, and one entry per line
below with `part`, `name`, `claim`, `holds`, `summary`, `problems`.

## (a) Three runs on the Mac

The oracle run writes a golden only for a probe whose three runs recorded the same bytes, writes a
line of `quarantine.txt` for a probe whose runs differed, and never both (PROMPT.md §7.2 items 3
and 4; `oracle/OracleHost/README.md`, whose own tests hold it to that). A golden carries the hash
of the probe source it was recorded from. So the three runs of a probe agreed exactly when the
probe is not quarantined and has a golden that is usable, clean, and of its source as it is, and
that is what is checked, for every probe of both sets. A tree without probes proves nothing.

The oracle is not asked again: its cache replays a probe whose source and environment have not
changed (PROMPT.md §4.5), so a second request would observe nothing new.

(a) decides `--verify-judges` only. A probe that waits for its oracle run, or that the oracle
quarantined, is a state §7.2 defines and the gates already handle; `make check` reports it on the
`VERIFY (a)` line and does not fail for it.

## (b) Ten broken implementations

Before M2 the implementation a Foundation probe observes on Linux is the stock toolchain's
(PROMPT.md §6.3, PROMPT_AMENDMENTS item 24), which is not ours to break, and nothing under
`Sources/` can change what a probe records. A broken implementation reaches the judges only as
what it makes a probe record, so that is where each one is made: the result document of every
passing probe the break applies to is replaced by the document the broken implementation would
have left, and judged against the real golden.

| Name | The implementation | What the probe then records |
|---|---|---|
| `integer_off_by_one` | a count or an index is one too large | the first recorded integer plus one |
| `boolean_inverted` | a predicate answers the opposite | the first recorded boolean inverted |
| `string_changed` | a string is built with another character | the first recorded string with a character added |
| `float_imprecise` | a computation loses precision | the first recorded floating-point number off by ten times the tolerance of §7.3 |
| `value_missing` | an API returns nil | the first recorded value that is not null replaced by null |
| `element_dropped` | a collection loses its last element | the first recorded non-empty array without its last element |
| `elements_reordered` | a collection comes in another order | the first recorded array whose reversal differs, reversed |
| `record_missing` | the code path that records last never runs | every record but the last |
| `crash` | the implementation crashes | the document the Linux probe runner writes for a crash |
| `hang` | the implementation never returns | the document the runner writes for a timeout |

"First" is depth first through the records in order. Only records of kind `value` are changed:
under the other kinds of `tools/comparator/README.md` a small difference is within the rule.
An eleventh break, `unimplemented` (the runner's document of a trap), must be `TRAP`, which is
not one of the ten and must not be `PASS` either.

For each break, all of this must be so:

- at least one public probe that passes records what the break changes (otherwise the line says
  `not proven`, and fails);
- every broken probe, public and holdout, is `FAIL` by the comparator's decision
  (`judge.examine`), and the verdict rests on the comparison of two usable documents, not on a
  document the comparator could not read;
- every probe that was not broken keeps its verdict;
- the command `tools/conform --root <tree> --results <broken results> --holdout --no-write --json`
  exits with status 1, reports exactly the expected result for every public probe, and reports
  for every area exactly the counts the broken holdout probes give.

That the same documents come out of a real build and a real run is not shown here: the runner's
self-check does that for `crash`, `timeout`, and `trap` in every run
(`conformance/ProbeKit/Linux/README.md`, "Self-check"), and the public probes that are `FAIL`
on Linux today, because the toolchain's Foundation differs from iOS, show it for recorded values.
From M2 on a break can be made under `Sources/`; that is a change of this unit, not of a rule.

## (c) A broken probe

In a copy of the tree (probes, goldens, `quarantine.txt`, results) the comparator writes its own
lists of passing probes; the lists of the tree itself are neither read nor written. The ratchet
must hold on the copy as it is. Then, one at a time and restored afterwards:

| Name | The probe | The ratchet must report |
|---|---|---|
| `probe_rewritten` | the first public probe listed, its source changed, with the result the runner gives the new source | that probe as `NO_GOLDEN`, and nothing else |
| `probe_removed` | the same probe, its source removed | that probe as `MISSING`, and nothing else |
| `holdout_probe_rewritten` | the first holdout probe listed, rewritten | its area as a holdout violation, and nothing else |
| `probe_fails` | the first public probe listed, source and golden untouched, its Linux result replaced by that of the first break of (b) that applies to it | that probe as `FAIL`, and nothing else |
| `probe_traps` | the same probe, its Linux result replaced by the runner's document of a trap | that probe as `TRAP`, and nothing else |
| `holdout_probe_fails` | the first holdout probe listed, made to fail in the same way | its area as a holdout violation, and nothing else |
| `holdout_probe_traps` | the same holdout probe, made to trap | its area as a holdout violation, and nothing else |

each with exit status 1 of `tools/conform --root <copy> --ratchet --json`.

## What is written

Everything is written below `.build/conform/conformance/holdout/verification/`, a path the hooks
close to implementers, and removed when the verification ends; what an earlier one left there is
replaced, and a symbolic link or a file in the way stops the verification with status 4. A
verification that breaks nothing (no probe passes) writes nothing and removes nothing. Under
`--ratchet` and `--verify-judges` it runs while `tools/conform` holds the runner's lock. Of a
holdout probe only counts and the names of areas are printed (RULEBOOK R56).

## Tests

`test_verify.py`, run by `tools/conform --selftest`. A verification that held whatever the
judges did would prove nothing, so for each of the eleven breaks and for the ratchet the tests
give it a judge that is blind to exactly that, once in the comparator's decision and once in the
command, and require the line to fail. The ratchet is tried blind to everything, blind to a
listed probe that is `FAIL`, and blind to one that is `TRAP`, each alone.
