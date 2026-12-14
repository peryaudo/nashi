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

Awaiting the oracle. Holdout inputs for the behaviors the public probes of those items observe:

- U24: `collapses_sweep_full_minute_second`, `collapses_sweep_week_day_hour`.
- U25: `positional_implicit_omitted_other`, `pad_positional_implicit_omitted`.
- U26: `phrases_overloads_de_DE`, `phrases_components_calendar_locale_other`.
- U27: `interval_nan_positional`.
- U28: `interval_large_negative_7e11`.
- U29: `unitsStyle_unnamed_other`.
- U30: `archive_keys_other`.
