<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BitmapContext

Rectangle drawing, bitmap creation, paths and clipping are judged on the Nashi target.
The latest public `make conform FILTER=CoreGraphics/BitmapContext` run reported
227/230 PASS (3 FAIL). The previously listed 55 path and clip traps now pass,
and `clip_mixed_infinite_path` passes.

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

Each fails on exact alpha bytes of clips with one positive infinite path extent.
The additional complete maps establish the general shape, constructor differences,
and dependence of the diagonal edge slopes on shifts, transforms and bitmap
size. They do not establish the exact endpoint conversion or rounding. The
failures are the nonfinite geometry gaps originally allowed by
`CoreGraphics/BitmapContextPaths`. All other public probes pass. The
`CoreGraphics/BitmapContextNonFinite` run again reported 227/230 PASS (3 FAIL).
The follow-up controls requested in the spec memo distinguish the stored path
elements, bitmap and clip dimensions, and finite-edge coverage quantization.
The three entries await those oracle observations.

Unsupported creation inputs trap pending implementation and oracle coverage:
color spaces beyond DeviceRGB, sRGB and DeviceGray, component widths other
than 8, and raw alpha and order flags outside the observed domains. The
five-bit DeviceRGB, premultipliedLast, default-order combination returns nil
(`create_five_bits`); other five-bit formats, including the documented
RGB noneSkipFirst layout, trap. The recorded unsupported 8-bit format pairs
and zero caller stride return nil.

Blend modes other than normal and copy trap at `setBlendMode(_:)`. These modes
await their own implementation and observations.
