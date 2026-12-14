# Holdout coverage (Foundation/KVO)

Each holdout probe observes a behavior that a public probe also observes with other inputs (R60).

- `u1_option_combined_other`: `u1_option_set_algebra`, `u1_option_raw_values`.
- `u2_change_init_raw_other`: `u2_change_init_raw`.
- `u3_setting_string_other`: `u3_setting_old_new`, `n1_string_value`.
- `u3_setting_old_other`: `u3_setting_old`.
- `u4_same_string_other`: `u4_same_value`.
- `u5_initial_other`: `u5_initial_new_old`, `u5_initial_none`.
- `u6_prior_string_other`: `u6_prior_old_new`, `u6_prior_only`.
- `u7_optional_to_value_other`: `u7_optional_nil`.
- `u9_duplicate_other`: `u9_duplicate_registration`.
- `u10_remove_without_context_other`: `u10_remove_without_context_two`, `b3_nil_context`.
- `b4_remove_second_context_other`: `b4_remove_with_context`.
- `a3_manual_string_other`: `a3_manual_pair`.
- `u11_crossed_pairs_other`: `a4_u11_nested_two_keys`, whose pairs of two keys it closes in the other order.
- `u12_manual_two_removals_other`: `u12_manual_removal`, `u12_manual_two_indexes`.
- `u12_manual_two_insertions_other`: `u12_manual_insert`, `u12_manual_two_indexes`.
- `u12_proxy_insert_end_other`: `u12_proxy_insert`, `u12_proxy_remove`, `u12_proxy_replace`.
- `u13_intersect_two_other`: `u13_intersect`.
- `u13_union_mixed_other`: `u13_union`, `u13_union_present`.
- `u13_set_overlap_other`: `u13_set`.
- `u13_proxy_union_other`: `u13_proxy_add_remove`, `u13_union`, `u13_minus`.
- `u14_dependent_three_other`: `u14_dependent_class_method`.
- `u15_deep_path_other`: `u15_path_replace_middle`, `b1_u15_path_change_leaf`.
- `u16_class_method_false_other`: `u16_class_method_false`, `n2_set_value_for_key`.
- `u17_observation_info_two_observers_other`: `u17_observation_info`, `u8_two_observers`.
- `u19_observe_string_other`: `u19_observe_initial`, `u21_invalidate_then_change`.
- `u19_observe_prior_only_other`: `u19_observe_prior`.
- `u20_observe_optional_between_values_other`: `u20_observe_optional_initial`, `u20_observe_optional_old_new`.
- `u21_release_by_nil_other`: `u21_release_observation`.
- `u23_key_path_pair_other`: `u23_key_path_pair`.
