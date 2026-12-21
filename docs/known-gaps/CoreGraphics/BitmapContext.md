<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BitmapContext

Rectangle drawing, bitmap creation, paths and clipping are judged on the Nashi target.
The latest public `make conform FILTER=CoreGraphics/BitmapContext` run with the repaired
dimensions probe and the two added controls reported 228/235 PASS (7 FAIL).
The previously listed 55 path and clip traps and `clip_mixed_infinite_path` pass.
`clip_infinite_extent_elements` passes with the C-imported element types, path
traversal, and distinct handling of explicit and absent path transforms.

The remaining failing public probes are:

- `clip_infinite_extent_coverage`: in `width_shift_finite_axis_context_coverage`,
  consecutive diagonal edge samples in rows 3–7 are 129, 131, 134, 137 and
  139 on the oracle. The target gives 128 at all five positions.
- `clip_infinite_extent_sizes`: in `32_scaled_coverage`, the first three
  upper-edge run alpha bytes in rows 25–27 are 70, 67 and 63 on the oracle.
  The target gives 72 at all three positions.
- `clip_infinite_extent_corner_sweep`: in `identity_y_-3_coverage`, the
  edge run alpha bytes at (row, run) indices (20, 0), (21, 1) and (22, 1)
  are 185, 187 and 189 on the
  oracle. The target gives 184 at all three positions. The small opposite
  edge runs in rows 21 and 22 have oracle alpha 9 and 10, versus 8 and 8.
- `clip_infinite_extent_finite_controls`: the first five partial diagonal bytes
  in `width_identity_integral_infinite` are 129, 131, 134, 137 and 139 on the
  oracle, versus 128 throughout on the target.
- `clip_infinite_extent_dimensions`: the repaired probe compares coverage on Linux.
  In `15x16_fresh_height_scale_coverage`, the first two run alpha bytes are 206
  and 18 on the oracle, versus 224 and 32 on the target.
- `clip_infinite_extent_origins`: in `16_width_identity_0.0_0.0_coverage`, the
  first five diagonal partial bytes are 129, 131, 134, 137 and 139 on the
  oracle, versus 128 throughout on the target.
- `clip_infinite_extent_construction`: in `width_4.0_translation_context_mutable_coverage`,
  the diagonal samples at (row, column) indices (26, 6), (27, 5), (28, 4),
  (29, 3) and (30, 2) are 130, 135, 141, 146 and 151 on the oracle, versus
  128 throughout on the target.

The coverage failures concern exact alpha bytes of clips with one positive infinite
path extent. The follow-up oracle controls establish agreement of clips made from
matching stored path elements and dependence on the current clip extent and absolute
device coordinates. They leave the general conversion of endpoints and last-byte
rounding unresolved, as described in the spec memo. The three original coverage
failures were explicitly allowed by `CoreGraphics/BitmapContextPaths`.

Unsupported creation inputs trap pending implementation and oracle coverage:
color spaces beyond DeviceRGB, sRGB and DeviceGray, component widths other
than 8, and raw alpha and order flags outside the observed domains. The
five-bit DeviceRGB, premultipliedLast, default-order combination returns nil
(`create_five_bits`); other five-bit formats, including the documented
RGB noneSkipFirst layout, trap. The recorded unsupported 8-bit format pairs
and zero caller stride return nil.

Blend modes other than normal and copy trap at `setBlendMode(_:)`. These modes
await their own implementation and observations.
