# Holdout coverage (Foundation/KVC)

Each holdout probe observes a behavior that a public probe also observes with other inputs (R60).

- every `*_other` holdout probe: the public probe of the same name without the `_other` suffix, except as listed below. For `s2_unwrap_int_other`, the negative fractional input is covered by `s2_unwrap_int_negative`.
- `o16_left_path_other`: `o16_left_path_max`.
- `m1_array_proxy_other`: `m1_array_proxy_remove_at` (removal by index).
- `m2_indexed_methods_other`: `m2_indexed_methods_insert_middle` (insertion before the end, with its index). Its log would also show an indexed removal, which `m2_indexed_methods_remove_at` observes.
- `m3_set_proxy_other`: `m3_set_proxy_remove` (removal).
- `d3_dictionary_values_other`: `d3_dictionary_values`, and `d3_dictionary_values_int` for the number read from an Int property.
- `d4_set_values_other`: `d4_set_values`, `d1_empty_keys` and `d5_set_values_log` for the empty dictionary, and `d4_set_values_int` for the number stored into an Int property.
- `g4_range_value_storage_other`: `g4_range_value_storage`, with another range and another number.
- `s8_value_to_rect_other` and `s8_responder_to_range_other` follow this rule; `s8_value_to_rect` and `s8_responder_to_range` are their public probes.

## Ended the process (holdout)

`s8_string_to_range_other` called `setValue(_:forKey:)` on an NSObject subclass with an `@objc var` of type NSRange and a nonzero value, passing the NSString "location=11 length=13". It ended the process: unrecognized selector `rangeValue` on the string. It was discarded and has no golden. Precondition (general): an NSString assigned by KVC to an NSRange property. One step short: `s8_responder_to_range_other` passes an object that answers `rangeValue`; `s8_value_to_rect_other` passes an NSValue to a struct setter. The public memo's "Ended the process" S8 entry in `docs/spec/Foundation/KVC.md` states the same precondition for NSString given to a struct setter; its public probes one step short are `s8_responder_to_range` and, with an NSValue, `s8_value_to_rect`.

## String classes

- `g15_access_ivars_string_other`: `g15_access_ivars_string` and `g15_access_ivars_mutable_string`, which record the same class property on the runtime classes of strings made from other inputs.
- `g15_subclass_ivar_mutable_string_other`: `g15_subclass_ivar_mutable_string` and `g15_subclass_ivar_string`, with a floating-point ivar under another name.
- `t3_read_only_length_mutable_string_other`: `t3_read_only_length_mutable_string` and `t3_read_only_length_string`, with a string made another way and another number.
