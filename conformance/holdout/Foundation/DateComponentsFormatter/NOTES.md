<!-- SPDX-License-Identifier: Apache-2.0 -->
# Holdout notes: Foundation/DateComponentsFormatter

## Ended the process

Oracle job 001797206429448-ae9990c8, `NSInvalidArgumentException` "Specifying positional units
with gaps is ambiguous, and therefore unsupported", raised from a `string` call on a formatter in
the positional style whose `allowedUnits` skips a unit of the sequence year, month, weekOfMonth,
day, hour, minute, second:

- `positional_week_month_other`: `string(from: TimeInterval(8000000))` with `[.month, .day]`
  (the stack does not say which of its two calls; only this set has a gap).
- `zero_amount_other_units_pad`: `string(from: TimeInterval(0))`, `pad`, `[.month, .day, .minute]`.

Both were repaired by filling the gap. Precondition as in the area's memo.

## Coverage of the memo's open items U24-U30

Holdout inputs for the behaviors the public probes of those items observe:

- U24: `collapses_sweep_full_minute_second`, `collapses_sweep_week_day_hour`.
- U25: `positional_implicit_omitted_other`, `pad_positional_implicit_omitted`.
- U26: `phrases_overloads_de_DE`, `phrases_components_calendar_locale_other`.
- U27: none; see the section below.
- U28: `interval_large_negative_7e11`, `interval_negative_huge_minute_second`.
- U29: `unitsStyle_assign_raw_middle` (a named raw value; the unnamed ones end the process).
- U30: `archive_keys_other`.

## Ended the process: non-finite interval and unnamed units style

Oracle job 001797208683530-bc53294d, `NSInternalInconsistencyException` in both cases. Each
receiver is a new formatter, `calendar` Gregorian, `en_US`, GMT, allowed units hour, minute,
second. Both probes are discarded.

- `interval_nan_positional`: `string(from: TimeInterval.nan)`, style positional. Precondition: the
  interval is not finite.
- `unitsStyle_unnamed_other`: the `unitsStyle` setter with `UnitsStyle(rawValue: 42)`.
  Precondition: the value is none of the six named styles.

## Coverage of the memo's open-coverage items U31-U35

- U31: `collapses_sweep_month_day_april`, `collapses_sweep_hebrew_year_month_other`,
  `collapses_sweep_minute_three_units`.
- U32: `interval_overflow_boundary_other` (intervals only; no holdout date pair).
- U33: `components_opposing_moderate_other` (small opposing magnitudes only).
- U34: `phrases_flags_ur_PK` (wrapping only; no holdout for the components' calendar).
- U35: `decoding_written_keys_other` (decoding only; no holdout for the key sets).

## Ended the process: opposing oversized components

Oracle job 001797210952504-8166ea59, no exception message. `components_oversized_opposing_other`
called `string(from: DateComponents)` on a new formatter (`calendar` Gregorian, `en_US`, GMT, style
abbreviated, allowed units year, month) with (year, month) of (4000000000, -48000000005) and
(-5000000000, 59999999990); which one ended the process is not known. No precondition can be
given; both pairs have opposite signs and both fields outside the Int32 range. The probe was
repaired in place with both fields inside the range. The nearest public inputs are those of the
memo's entry for the same job. The repaired probe ended the process again (below) and is discarded.

## Ended the process: opposing components inside the Int32 range

Oracle job 001797211136122-88f47561, no exception message. The repaired
`components_oversized_opposing_other` called the same method on the same receiver state with
(2000000000, -2100000000) and (-1500000000, 1900000005); which one ended the process is not
known. No precondition can be given. One step short and the nearest inputs are the public ones of
the memo's entry for this job.

## Holdout run of the current build

With this round's probes set aside, the run printed public 360/360 PASS; holdout 96/101 PASS
(5 FAIL), so the five failures predate this round.

- Four are build failures: `coding_round_trip_other_settings`, `copy_keeps_other_properties`,
  `zeroBehavior_getter_other`, `zeroBehavior_init_rawValue_other`. The Nashi Swift frontend aborts
  in `TypeConverter::verifyTrivialLowering` on the `BitwiseCopyable` conformance of
  `DateComponentsFormatter.ZeroFormattingBehavior` (assertion in `TypeLowering.cpp`), in SILGen of
  the last of these. The cause is in the declaration or the toolchain, not in the probe sources.
- The fifth compiled and is not one of those four; `phrases_overloads_de_DE` is the holdout result
  whose records differ from its golden.

## Coverage of the memo's asked items U36-U38

- U36: `collapses_sweep_month_day_november` (month/day from a 30-day month only; no holdout for
  January 31, fall-back or year/day).
- U37: `interval_cutoff_other` (positive intervals only).
- U38: `language_list_he_IL_short_other`, `language_list_he_IL_full_other`.

## Coverage of the memo's asked items U39-U41

- U39: `collapses_sweep_year_day_before_leap_other`, `collapses_sweep_year_day_after_leap_other`.
- U40: `language_list_he_IL_long_full_other`, `language_list_he_IL_long_spellOut_other`,
  `language_list_he_IL_long_short_other`, `language_list_he_IL_long_positional_other` (no holdout
  for brief or abbreviated).
- U41: `interval_cutoff_reference_near_limit_other`, `interval_cutoff_reference_past_limit_other`,
  `interval_cutoff_reference_distant_other`.
