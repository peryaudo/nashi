<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/LayoutConstraints: known gaps

A baseline area: nothing is implemented on the target.

## Not transcribed

- `NSLayoutAnchor.item`, `name`, `hasAmbiguousLayout` and `constraintsAffectingLayout`: the UIKit pages
  (under <https://developer.apple.com/documentation/uikit/nslayoutanchor>) give only Objective-C
  declarations and no description or availability, so no Swift declaration is known.
- `UILayoutGuide()`: no page for the initializer (it answered 404); the class page only tells to
  instantiate a guide.
- Arithmetic on `UILayoutPriority`: the type's page lists none.
- `NSDirectionalEdgeInsets`, `UIKeyboardLayoutGuide`, `UITrackingLayoutGuide`: not part of this item.

## Not specified

- The visual format language behind `constraints(withVisualFormat:options:metrics:views:)`.
- Ambiguous and contradictory constraint sets and the members that diagnose them.
- The documented exceptions of activation, creation and priority changes.

## Probes failing on Linux

`make conform FILTER=UIKit/LayoutConstraints` on this baseline: public 0/116 PASS, 116 FAIL, 0 TRAP. None is
quarantined or in `conformance/PASSING.txt` by this item. Each of the 116 printed `build_error` with
`no such module 'UIKit'`; the area item owes all of them.

`activation_repeated`, `add_constraint_on_closest_ancestor`, `add_constraint_on_higher_ancestor`,
`additional_safe_area_insets`, `alignment_insets_under_constraints`, `alignment_rect_conversion`,
`anchor_object_identity`, `aspect_ratio_on_one_view`, `attribute_raw_values`,
`autoresizing_entries_in_constraints`, `baselines_of_a_plain_view`, `centering_an_odd_size`,
`competing_optional_equalities`, `compile_NSLayoutAnchor`, `compile_NSLayoutConstraint`,
`compile_NSLayoutConstraint_FormatOptions`, `compile_NSLayoutConstraint_enums`, `compile_NSLayoutDimension`,
`compile_NSLayoutXAxisAnchor`, `compile_NSLayoutYAxisAnchor`, `compile_UILayoutGuide`,
`compile_UILayoutPriority`, `compile_conformances`, `compression_decides_horizontal_shrink`,
`compression_decides_vertical_shrink`, `constant_change_timing`, `constraint_mutable_properties`,
`constraint_to_frame_positioned_sibling`, `constraints_order_after_activation`,
`content_priorities_of_plain_and_sized_views`, `content_priorities_set_per_axis`,
`content_priority_change_after_layout`, `detached_safe_area_guide_with_bounds_origin`,
`dimension_constant_family`, `dimension_pair_family`, `equal_spacer_guides`,
`fitting_priorities_and_target_size`, `fitting_size_of_fixed_children`, `fitting_size_without_constraints`,
`format_options_raw_values`, `fractional_constants`, `frame_written_to_constrained_view`,
`frames_before_and_after_layout`, `guide_anchor_items`, `guide_layout_frame_timing`, `holder_cousins`,
`holder_guides`, `holder_siblings_and_parent`, `holder_single_view_constraints`,
`horizontal_attribute_pairs`, `hugging_decides_horizontal_stretch`, `hugging_decides_vertical_stretch`,
`initializer_between_two_views`, `initializer_constant_with_multiplier_one`,
`initializer_constant_with_multiplier_zero`, `intrinsic_no_metric_dimension`,
`intrinsic_size_with_corner_pins`, `intrinsic_zero_and_negative`, `invalidated_intrinsic_size`,
`layout_guides_order_and_system_guides`, `layout_in_a_window`, `layout_of_the_leaf_only`,
`layout_subviews_counts_after_changes`, `leading_and_trailing_margin_attributes`,
`leading_under_right_to_left_ancestors`, `leading_with_right_to_left_subview_only`,
`leading_with_right_to_left_superview`, `left_and_right_under_right_to_left`,
`lower_bound_with_optional_equality`, `margin_attributes_in_the_initializer`,
`margin_change_moves_pinned_view`, `margins_of_detached_views`, `margins_set_and_negative`,
`margins_without_safe_area_or_system_minimum`, `moving_a_layout_guide`, `moving_to_another_parent`,
`multiplier_on_center_attribute`, `multiplier_on_trailing_attribute`, `offset_dimension_forward`,
`offset_dimension_reversed`, `optional_chain_remainder`, `optional_equality_between_two_bounds`,
`optional_priority_change`, `optional_width_against_intrinsic_priorities`, `preserved_superview_margins`,
`priority_constants`, `priority_construction_and_order`, `relation_and_axis_raw_values`,
`removal_from_superview`, `remove_constraint_from_other_view`, `removing_a_layout_guide`,
`removing_a_subtree`, `repeated_factory_calls`, `replacing_a_constraint`,
`required_size_against_intrinsic_size`, `rounding_under_a_fractional_parent`,
`safe_area_of_root_and_children`, `size_multiplier_of_superview`, `superview_resize`,
`system_spacing_between_siblings`, `system_spacing_constraint_data`,
`system_spacing_from_baselines_and_centers`, `system_spacing_from_container_edges`, `three_equal_thirds`,
`transformed_constrained_view`, `translates_and_requires_defaults`, `update_and_layout_pass_order`,
`update_and_layout_pass_order_in_window`, `update_constraints_if_needed`,
`upper_bound_with_optional_equality`, `vertical_attribute_pairs`, `view_anchor_items_and_attributes`,
`views_pinned_to_margins_guide`, `views_pinned_to_safe_area_guide`, `x_anchor_constraint_family`,
`y_anchor_constraint_family`.
