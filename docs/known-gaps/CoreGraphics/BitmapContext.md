<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BitmapContext

Rectangle drawing and bitmap creation are judged on the Nashi target.
The following public probes wait for BitmapContextPaths (path creation,
path filling, ellipse drawing, and clipping, including clip state):

- begin_path, clear_state
- clip_bounds_transformed, clip_discards_path, clip_empty_array, clip_empty_array_restricted
- clip_empty_path, clip_empty_path_restricted, clip_empty_rect, clip_even_odd, clip_intersection
- clip_negative_rect, clip_path, clip_rect, clip_rect_union, closed_triangle
- context_ellipse_absolute_winding, context_rect_absolute_winding
- ellipse_discards_path, ellipse_initializer_absolute_winding, ellipse_negative, ellipse_path
- empty_ellipse, empty_fill_path, fill_discards_path, fill_ellipse, line_without_point
- mutable_ellipse_absolute_winding, mutable_rect_absolute_winding, mutable_rounded_absolute_winding
- nested_ellipse_evenOdd, nested_ellipse_winding, nested_rect_evenOdd, nested_rect_winding, nested_state
- open_triangle, path_fixed_at_add, path_survives_state, path_transform_order
- rect_initializer_absolute_winding, rect_path_init, rect_path_transform, reset_clip
- rounded_above_half, rounded_both_dimensions_above_half, rounded_equal_radii_oblong, rounded_half
- rounded_initializer_absolute_winding, rounded_mutable, rounded_negative, rounded_one_dimension_above_half
- rounded_radii, rounded_unequal, rounded_zero, unmatched_restore
