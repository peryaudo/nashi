<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BitmapContext

Rectangle drawing, bitmap creation, paths and clipping are judged on the Nashi target.
The latest public `make conform FILTER=CoreGraphics/BitmapContext` run reported
228/233 PASS (5 FAIL), up from 227/233 before the path-element implementation.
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
- `clip_infinite_extent_dimensions`: the target probe crashes in ProbeKit while
  recording the first `CGRect` bounds value. The probe now uses explicit numeric
  component arrays as in `clip_infinite_extent_coverage`. A new oracle answer and
  target run are needed to compare the coverage on Linux.

The coverage failures concern exact alpha bytes of clips with one positive infinite
path extent. The follow-up oracle controls establish the stored path elements and
dependence on the current clip extent. They leave the general conversion of endpoints
and last-byte rounding unresolved, as described in the spec memo. Further controls
vary the prior clip origin jointly with the infinite rectangle and compare clips of
paths with matching elements obtained through different construction routes. The three original
coverage failures were explicitly allowed by `CoreGraphics/BitmapContextPaths`.

Unsupported creation inputs trap pending implementation and oracle coverage:
color spaces beyond DeviceRGB, sRGB and DeviceGray, component widths other
than 8, and raw alpha and order flags outside the observed domains. The
five-bit DeviceRGB, premultipliedLast, default-order combination returns nil
(`create_five_bits`); other five-bit formats, including the documented
RGB noneSkipFirst layout, trap. The recorded unsupported 8-bit format pairs
and zero caller stride return nil.

Blend modes other than normal and copy trap at `setBlendMode(_:)`. These modes
await their own implementation and observations.
