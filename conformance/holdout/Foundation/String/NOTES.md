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
  the lossy call. `data_japanese_hiragana_lossy_run_<base>_<run>` asks each base
  and run in lossy mode by itself, and
  `data_japanese_hiragana_lossy_single_mark_other` asks the nearest shorter runs.
  If one of the lossy probes ends the process, its base and run identify the
  input; record that here before discarding it.
