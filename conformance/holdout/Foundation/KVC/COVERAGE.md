# Holdout coverage (Foundation/KVC)

Each holdout probe observes a behavior that a public probe also observes with other inputs (R60).

- every `*_other` holdout probe: the public probe of the same name without the `_other` suffix, except `o16_left_path_other`, which `o16_left_path_max` covers. For `s2_unwrap_int_other`, the negative fractional input is covered by `s2_unwrap_int_negative`.
- `s8_string_to_range_other` and `s8_value_to_rect_other` follow this rule; `s8_string_to_range` and `s8_value_to_rect` are their public probes.
