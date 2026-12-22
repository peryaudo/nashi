<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BitmapContext

Rectangle drawing, bitmap creation, paths and clipping are judged on the Nashi target.
The public `make conform FILTER=CoreGraphics/BitmapContext` run reports
230/249 PASS (19 FAIL).
The previously listed 55 path and clip traps and `clip_mixed_infinite_path` pass.
`clip_infinite_extent_elements` passes with the C-imported element types, path
traversal, and distinct handling of explicit and absent path transforms.

The 19 failing public probes are listed below. Positions are (memory row, column)
and values are alpha bytes. Differences in the clips of a rectangle with one
infinite extent are the moving diagonal edge, whose rule is open (see the spec
memo). Differences on finite paths are one byte; they are the target's linear edge
coverage and do not come from nonfinite input.

- `clip_infinite_extent_coverage`: in `width_shift_finite_axis_context_coverage`, at (3–7, 4–8) the oracle records 129, 131, 134, 137, 139; the target gives 128 at all five.
- `clip_infinite_extent_sizes`: in `32_scaled_coverage`, at (25, 6), (26, 7), (27, 8) the oracle records 70, 67, 63; the target gives 72 at all three.
- `clip_infinite_extent_corner_sweep`: in `identity_y_-3_coverage`, at (20, 4), (21, 5), (22, 6) the oracle records 185, 187, 189; the target gives 184 at all three.
- `clip_infinite_extent_dimensions`: in `15x16_fresh_height_scale_coverage`, at (0, 0), (0, 1) the oracle records 206, 18; the target gives 224, 32.
- `clip_infinite_extent_origins`: in `16_width_identity_0.0_0.0_coverage`, at (35–39, 4–8) the oracle records 129, 131, 134, 137, 139; the target gives 128 at all five.
- `clip_infinite_extent_construction`: in `width_4.0_translation_context_mutable_coverage`, at (26, 6), (27, 5), (28, 4), (29, 3), (30, 2) the oracle records 130, 135, 141, 146, 151; the target gives 128 at all five.
- `clip_infinite_extent_prior_fractional`: in `16.0_integral_width_identity_fixed_coverage`, at (35–37, 4–6) the oracle records 129, 131, 134; the target gives 128 at all three.
- `clip_infinite_extent_prior_mask`: in `height_rect_prior_width_4.0_scale_coverage`, at (27, 8) the oracle records 60; the target gives 72.
- `clip_infinite_extent_finite_controls`: in `width_identity_integral_infinite`, at (3–7, 4–8) the oracle records 129, 131, 134, 137, 139; the target gives 128 at all five. A finite record, `width_identity_integral_24.0_first_minus`, has 160 at (14, 10) on the oracle and 159 on the target.
- `clip_infinite_extent_boundary_height_16`: in `scale_0.0_0.0_0.0_0.0_infinite`, at (32, 0), (32, 1) the oracle records 206, 18; the target gives 224, 32. A finite record, `identity_0.0_0.0_0.0_0.0_-0.125_0.0`, has 128 at (32, 1) on the oracle and 127 on the target.
- `clip_infinite_extent_boundary_height_32`: in `scale_0.0_0.0_0.0_0.0_infinite`, at (31, 0), (32, 0) the oracle records 18, 207; the target gives 32, 224. A finite record, `identity_0.0_0.0_0.0_0.0_-0.125_0.0`, has 128 at (31, 0) on the oracle and 127 on the target.
- `clip_infinite_extent_boundary_width_16`: in `identity_0.0_0.0_0.0_0.0_infinite`, at (35–39, 4–8) the oracle records 129, 131, 134, 137, 139; the target gives 128 at all five. A finite record, `identity_0.0_0.0_0.0_0.0_-0.125_-0.125`, has 127 at (35, 4) on the oracle and 126 on the target.
- `clip_infinite_extent_boundary_width_32`: in `identity_6.0_3.0_0.0_0.0_infinite`, at (33–37, 11–15) the oracle records 131, 133, 136, 138, 140; the target gives 128 at all five. A finite record, `identity_0.0_0.0_0.0_0.0_-0.125_-0.125`, has 127 at (35, 4) on the oracle and 126 on the target.
- `clip_infinite_extent_extreme_height`: in `16.0_scale_infinite`, at (32, 0), (32, 1) the oracle records 206, 18; the target gives 224, 32. A finite record, `16.0_identity_16_absolute`, has 128 at (43, 12) on the oracle and 127 on the target.
- `clip_infinite_extent_extreme_width`: in `16.0_identity_infinite`, at (35–39, 4–8) the oracle records 129, 131, 134, 137, 139; the target gives 128 at all five. A finite record, `16.0_identity_17_absolute`, has 128 at (35, 4) on the oracle and 127 on the target.
- `clip_infinite_extent_shared_height`: in `16.0_scale_infinite`, at (32, 0), (32, 1) the oracle records 206, 18; the target gives 224, 32. A finite record, `16.0_identity_16_shared`, has 126 at (32, 1) on the oracle and 127 on the target.
- `clip_infinite_extent_shared_width`: in `16.0_identity_infinite`, at (35–39, 4–8) the oracle records 129, 131, 134, 137, 139; the target gives 128 at all five. A finite record, `16.0_identity_16_shared`, has 128 at (35, 4) on the oracle and 127 on the target.
- `clip_infinite_extent_slopes_height`: All differences are in finite records. In `16.0_identity_unit`, the oracle records 128 at (32, 1) and the target gives 127.
- `clip_infinite_extent_slopes_width`: All differences are in finite records. In `16.0_identity_minus_13`, the oracle records 127 at (40, 4) and the target gives 128.

Unsupported creation inputs trap pending implementation and oracle coverage:
color spaces beyond DeviceRGB, sRGB and DeviceGray, component widths other
than 8, and raw alpha and order flags outside the observed domains. The
five-bit DeviceRGB, premultipliedLast, default-order combination returns nil
(`create_five_bits`); other five-bit formats, including the documented
RGB noneSkipFirst layout, trap. The recorded unsupported 8-bit format pairs
and zero caller stride return nil.

Blend modes other than normal and copy trap at `setBlendMode(_:)`. These modes
await their own implementation and observations.
