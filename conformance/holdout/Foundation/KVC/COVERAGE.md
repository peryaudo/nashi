# Holdout coverage (Foundation/KVC)

Each holdout probe observes a behavior that a public probe also observes with other inputs (R60).

- every `*_other` holdout probe: the public probe of the same name without the `_other` suffix, except `o16_left_path_other`, which `o16_left_path_max` covers. For `s2_unwrap_int_other`, the negative fractional input is covered by `s2_unwrap_int_negative`.
- `s8_value_to_rect_other` and `s8_responder_to_range_other` follow this rule; `s8_value_to_rect` and `s8_responder_to_range` are their public probes.

## Ended the process (holdout)

`s8_string_to_range_other` called `setValue(_:forKey:)` on an NSObject subclass with an `@objc var` of type NSRange and a nonzero value, passing the NSString "location=11 length=13". It ended the process: unrecognized selector `rangeValue` on the string. It was discarded and has no golden. Precondition (general): an NSString assigned by KVC to an NSRange property. One step short: `s8_responder_to_range_other` passes an object that answers `rangeValue`; `s8_value_to_rect_other` passes an NSValue to a struct setter.
