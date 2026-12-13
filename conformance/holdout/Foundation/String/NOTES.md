<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/String holdout notes

## Ended the process

- 2026-12-13, oracle result `001797205186202-f2cf50aa`.
  `data_japanese_hiragana_voicing_runs_other` ended the process with
  `NSInternalInconsistencyException` ("didn't convert all characters") from
  `data(using:allowLossyConversion:)`.
- Receiver: a native Swift string or a slice of one (the throwing object is the
  native string storage), from a hiragana or supplementary base followed by a run
  of U+3099 / U+309A.
- Inputs: the bases U+3053, U+3075, U+3093 and U+1F40C, each with the runs
  309A 309A, 3099 309A and 3099 309A 3099 3099, as the String `m` + base + run
  and as the slices of `[[` + base + run + `7` from the base and from the first
  mark, in Shift JIS and Japanese EUC, lossy and strict.
- The run gave no individual records, so which call raised is not known. No
  precondition can be given yet.
- The probe under that name now records the strict mode only, one step short of
  the lossy call, and has a golden.
- 2026-12-13, oracle result `001797205317803-bdfce045`. The same exception ended
  the process in five lossy-mode probes, all since discarded:
  `data_japanese_hiragana_lossy_run_<base>_<run>` for `ko_semivoicedTwice`,
  `n_four`, `n_semivoicedTwice` and `n_voicedSemivoiced`, and
  `data_japanese_hiragana_lossy_single_mark_other`.
- Call: `data(using:allowLossyConversion: true)` with Shift JIS or Japanese EUC.
- Receiver and state: the native String and the two slices named above. No
  single call was isolated: each probe gave no individual records.
- Inputs: U+3053 with 309A 309A; U+3093 with 309A 309A, 3099 309A and
  3099 309A 3099 3099; and, in the single-mark probe, U+3053, U+3075, U+3093 and
  U+1F40C each with 3099 and with 309A.
- Nearest inputs that did not raise: the lossy run probes of U+3075 and U+1F40C
  with all three runs, U+3053 with 3099 309A and 3099 309A 3099 3099, and the
  strict mode on every base and run.
- Precondition: none can be given. The crashing inputs are on U+3053 and U+3093,
  but other bases with no composed form convert in the public probe
  `data_japanese_hiragana_voicing_runs`. Nashi adds no trap.
- `data_japanese_hiragana_lossy_single_mark_composing_other` asks again the
  single marks on bases whose longer runs did not raise.
