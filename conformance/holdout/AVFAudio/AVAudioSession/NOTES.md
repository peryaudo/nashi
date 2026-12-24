<!-- SPDX-License-Identifier: Apache-2.0 -->
# AVFAudio/AVAudioSession: holdout account

Review findings 8 and 11, raised after the probe set closed, so no probe was changed. As the review states them (not
re-checked against a target run here):

- `chat_modes_entered_from_recording` runs after an activation and its golden reads options 3, without the far-field
  bit, against the implemented activation rule.
- `combined_options_across_categories` reads 44 and 99 without the bit until its `capture` row (262149); later rows and
  later probes carry it, including `long_form_combined_with_input` under a long-form policy.
- Its `capture` row records `farFieldInput` with `allowBluetoothHFP` and `mixWithOthers` (-50, category record); the
  target traps.
- Its `unknownBits` row records that bit 1<<20 is accepted and dropped; the target traps.
- `unusual_rate_and_duration_requests`, `rate_odd`: 12345 is granted 12000; the target grants 11025. The same probe
  restores its preferences to 0, leaving the granted values changed.

Public goldens record none of the last three behaviors (R60 is not met for them).

Review finding 13: every probe here that records `categoryOptions` through its state helper now leaves the far-field bit
out, which answers the order dependence described above once the goldens are recorded again.
