<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BitmapContext

Rectangle drawing and bitmap creation are judged on the Nashi target.
The public `make conform FILTER=CoreGraphics/BitmapContext` run reported
149/204 PASS (55 TRAP). All 55 traps are the probes listed below.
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

Unsupported creation inputs trap pending implementation and oracle coverage:
color spaces beyond DeviceRGB, sRGB and DeviceGray, component widths other
than 8, and raw alpha and order flags outside the observed domains. The
five-bit DeviceRGB, premultipliedLast, default-order combination returns nil
(`create_five_bits`); other five-bit formats, including the documented
RGB noneSkipFirst layout, trap. The recorded unsupported 8-bit format pairs
and zero caller stride return nil.

Blend modes other than normal and copy trap at `setBlendMode(_:)`. These modes
await their own implementation and observations.

The API inventory is partial. `tools/api-docs-check --check` rejects target
activation because the type entries for CGBitmapInfo, CGBlendMode, CGContext,
CGImageAlphaInfo, CGMutablePath and CGPath have `membersTranscribed: false`.
Completing the documented member inventory and adding compile probes for the
current symbols under PROMPT.md §7.5 and ADR-0186 are needed before the target
area can land. The existing partial-inventory flags accurately describe the
scope of the current declarations and must remain until that work is done.
