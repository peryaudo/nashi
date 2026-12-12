Foundation/IndexSet holdout corrections (PROMPT.md section 7.2 item 5)

Ten holdout probes had no golden and were not quarantined; each is discarded and replaced by one
that asks the nearest input the recorded goldens give reason to think the process survives.

| Discarded | Replacement |
|---|---|
| codable_decode_location_minus_3_length_2 | codable_decode_location_minus_3_end_0 (decode of -3, 3) |
| codable_encode_set_holding_negative_two_and_9 | codable_encode_set_holding_negative_one_and_9 |
| equatable_insert_negative_two_against_union | equatable_insert_negative_one_against_union_with_7_and_50 |
| form_union_after_overlapping_insert_two | form_union_empty_after_overlapping_insert_to_10 |
| form_union_set_holding_negative_two | form_union_set_holding_negative_one_into_9_and_70 |
| insert_negative_two_twice | insert_negative_one_twice_into_set_holding_7 |
| insert_range_int_min_to_10 | insert_range_length_int_max_end_10 ((Int.min + 11)..<10) |
| insert_range_location_minus_3_length_2 | insert_range_location_minus_3_end_0 |
| insert_single_negative_three_into_set_holding_9_and_70 | insert_single_negative_one_into_9_and_70 |
| integer_greater_than_after_overlapping_insert_two | integer_greater_than_after_overlapping_insert_to_10 |

No oracle log named the cause for these; a replacement that itself ends the process is discarded
the same way with no further replacement.

Oracle run of 2026-12-11: one holdout probe had no golden and was not quarantined,
form_union_empty_after_overlapping_insert_to_10. A crash is not quarantined (only runs that
disagree are; PROMPT.md 7.2 items 4 and 5), so its source was removed by the probe author, with no
replacement, by the rule above; its inputs stay recorded here. The other 86 have goldens.
