<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BitmapContext

The declaration item introduces the bitmap context and path API surface.
Drawing and path behavior await BitmapContextFills and BitmapContextPaths.
The following public behavioral probes invoke the declared traps:

- alpha_clamp, alpha_product, alpha_replacement, automatic_stride, begin_path, caller_memory
- clear_negative_rect, clear_normal_alpha, clear_rect, clear_state
- clip_bounds_transformed, clip_discards_path, clip_empty_array, clip_empty_array_restricted
- clip_empty_path, clip_empty_path_restricted, clip_empty_rect, clip_even_odd, clip_intersection
- clip_negative_rect, clip_path, clip_rect, clip_rect_union, closed_triangle
- color_device_to_srgb, color_spaces, concatenate, context_ellipse_absolute_winding, context_rect_absolute_winding
- copy_blend, create_five_bits, create_gray_space, create_negative_width, create_odd_stride
- create_short_stride, create_straight_alpha, create_zero_height, create_zero_width
- default_fill, ellipse_discards_path, ellipse_initializer_absolute_winding, ellipse_negative, ellipse_path
- empty_ellipse, empty_fill_path, empty_rect, empty_rect_array, empty_rect_height
- fill_discards_path, fill_ellipse, format_big_endian, format_first, format_skip_last
- gray_alpha_clamp, gray_fill, infinite_rect, initial_memory, line_without_point, mirror
- mutable_ellipse_absolute_winding, mutable_rect_absolute_winding, mutable_rounded_absolute_winding, negative_rect
- nested_ellipse_evenOdd, nested_ellipse_winding, nested_rect_evenOdd, nested_rect_winding, nested_state
- normal_blend, null_rect, open_triangle, overlapping_rects, path_fixed_at_add, path_survives_state, path_transform_order
- rect_initializer_absolute_winding, rect_path_init, rect_path_transform, reset_clip, rgb_clamp, rgb_fill, rotate
- rounded_above_half, rounded_both_dimensions_above_half, rounded_equal_radii_oblong, rounded_half
- rounded_initializer_absolute_winding, rounded_mutable, rounded_negative, rounded_one_dimension_above_half
- rounded_radii, rounded_unequal, rounded_zero, row_order, scale, singular_scale, translate, unmatched_restore

All 180 public probe sources typecheck together against the Nashi target.
The standard conform invocation still runs this area with the official Linux
toolchain because the area is scheduled for target activation in
BitmapContextFills. That toolchain lacks CoreGraphics, affecting every probe
in the area, including the compile probes and the value-type observations.

`alpha_case_collection` records `Swift.Array<__C.CGImageAlphaInfo>` on the oracle.
The target reports `Swift.Array<CoreGraphics.CGImageAlphaInfo>` and the same
ordered raw values, so the probe needs a collection type comparison independent
of the imported C module's name.
