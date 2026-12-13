# Holdout coverage (Foundation/KVC)

Each holdout probe observes a behavior that a public probe also observes with other inputs (R60).

- every `*_other` holdout probe: the public probe of the same name without the `_other` suffix, except `o16_left_path_other`, which `o16_left_path_max` covers. For `s2_unwrap_int_other`, the negative fractional input is covered by `s2_unwrap_int_negative`.
