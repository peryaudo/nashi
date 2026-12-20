<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/ImageDrawing

- 2026-12-19 (spec): the pages say nothing of the filters behind `CGInterpolationQuality.default`,
  `low`, `medium` and `high`. U7 records 0, 63, 192, 255 for
  `interpolation_default_false` and `interpolation_high_false`, and 0, 0, 255, 255
  for `interpolation_none_false` and `interpolation_none_true`. The general
  default filter is unresolved. U8 records the same samples at equal size
  for all five qualities.
- The ImageIO decode milestone implements only pixel-aligned one-to-one drawing.
  `CGContext.draw(_:in:byTiling:)` traps on resampling, including scaling by the
  CTM. `interpolation_default_false`, `interpolation_high_false`,
  `interpolation_none_false`, `interpolation_none_true`, `enlarge_eight`,
  `enlarge_unequal`, `scale_ctm`, `reduce_2_2_false`, `reduce_2_2_true`,
  `reduce_3_3_false`, `reduce_4_2_false`, `reduce_4_4_false`, `reduce_4_4_true`,
  `rotate_thirty`, `shear`, `tile_enlarged`, `tile_reduced` and `tile_scale`
  await interpolation quality and resampling support in ImageDrawing.
- Decode arrays are rejected at drawing time. U21 records inversion,
  range expansion and premultiplied decoding in `decode_gray_invert`,
  `decode_gray_range`, `decode_rgb_skip` and `decode_premultiplied`.
  These remain unimplemented. Floating components are also rejected;
  U16 records the actual colors in `format_rgba_half` and `format_rgba_float`,
  and U19 records clamping in `float_outside_range`.
- Drawing accepts the device RGB, sRGB, device gray and generic gamma 2.2 gray
  spaces used by the existing ordinary image probes, with RGB indexed palettes
  limited to device RGB and sRGB bases. Other source color spaces, including
  generic RGB and extended linear RGB and gray, require color conversion before
  drawing and are rejected until this is implemented.
- 2026-12-19 (spec): edges of drawn images, fractional scale factors, and images whose color space is of
  another model than the context's are neither documented nor probed (the memo, "Not probed").
