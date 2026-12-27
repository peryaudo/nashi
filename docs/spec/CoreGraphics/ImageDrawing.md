<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/ImageDrawing

Spec memo for drawing a `CGImage` into a bitmap `CGContext` with `draw(_:in:byTiling:)`
(PROMPT.md §7.6 step 2, a baseline area: nothing under `Sources/`). Documentation statements are
own-words summaries of the cited pages.

State of this memo (2026-12-19): the oracle has recorded the 168 public goldens for this area.
The numbered oracle answers below cite those goldens by probe id, relative to
`CoreGraphics/ImageDrawing/` unless otherwise qualified.

## Sources

Fetched 2026-12-19, at most one page per second (for the reference pages, their DocC data). `CG` is
`https://developer.apple.com/documentation/coregraphics`, `Q` is
`https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d`
(the archived Quartz 2D Programming Guide).

| Tag | Page |
|---|---|
| [draw] | CG/cgcontext/draw(_:in:bytiling:) |
| [tone] | CG/cgcontext/draw(_:in:by:options:) |
| [iq] | CG/cgcontext/interpolationquality |
| [IQ] | CG/cginterpolationquality, and the pages of `default`, `none`, `low`, `medium`, `high`, `init(rawvalue:)` |
| [should] | CG/cgimage/shouldinterpolate |
| [Qimg] | Q/dq_images/dq_images.html |
| [Qov] | Q/dq_overview/dq_overview.html, "Quartz 2D Coordinate Systems" |

## Scope

The 13 entries of `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/ImageDrawing"` are
`CGInterpolationQuality` whole (`"membersTranscribed": true`): the type, the five conformances [IQ]
lists that the oracle compiler accepts, its five cases, `init(rawValue:)`, and `rawValue`, which has no page under the type and is the
`RawRepresentable` requirement with the type that the initializer takes. `Copyable`, `Escapable` and
`SendableMetatype` have no entries, as in the other areas. [IQ] and its members give no version for
any platform, so `availability` is empty.

The 2026-12-19 oracle compiler rejected the documented conformances to
`CustomDebugStringConvertible`, `Decodable` and `Encodable`. Their API entries have been
removed, and the original probes now record dynamic conformance checks. The array's
conditional Codable conformances are also checked by `quality_codable` instead of attempting
JSON encoding or decoding with the rejected element constraints.

The entries of `CGContext.draw(_:in:byTiling:)` and `CGContext.interpolationQuality` are in
`CoreGraphics/CGContext` ([CGContext.md](CGContext.md)) with their compile probes. Their behavior is
specified and probed here. `draw(_:in:)` with an image is the call that leaves `byTiling` out; the
member with exactly that name takes a `CGLayer` and is not of this area.

Elsewhere: images as values ([CGImage.md](CGImage.md)); clipping to images, `masking(_:)` and color
masking (`CoreGraphics/ClipMasks`); the arithmetic of the blend modes
([BlendModes.md](BlendModes.md)); shadows of images ([Shadows.md](Shadows.md)); `CGLayer`,
and drawing with tone mapping [tone] (the known gaps of `CoreGraphics/CGContext`).

## Documented behavior

Placement [draw]
- The rectangle is in user space. The image is scaled to fill it, with unequal factors if the
  proportions differ.
- `byTiling` is `false` by default: one copy in the rectangle.
- With `true`, copies fill the whole clipping region. The rectangle gives the origin and the size
  of a tile. The tiling happens in user space, so the CTM acts on it; a pattern differs in this.

Coordinates [Qov]
- The CTM acts on images as on other drawing. Under a CTM that negates y, as UIKit sets up, the image
  comes out mirrored relative to a context with the default coordinates.

Interpolation [iq] [IQ] [should] [Qimg]
- `interpolationQuality` is part of the graphics state and a hint: a context need not support each
  level. `none` means no interpolation; `low`, `medium` and `high` trade speed for quality in that
  order; `default` is the default level.
- The image has a setting of its own, `shouldInterpolate`, which says whether an interpolation is to
  be applied when it is resized. No page says how the two settings combine.

Color and alpha [Qimg]
- Premultiplied kinds store color already multiplied by alpha; the straight kinds leave that
  multiplication to the drawing. The image's decode array and rendering intent take part in drawing.
- An image mask has no color: it is painted with the current fill color. A sample is an inverse
  alpha: 0 paints fully, the largest sample does not paint.
- Images are composited under the context's blend mode like other drawing.

### Expected values

Derived here, not stated by a page. N1 is confirmed at the sampled centers and corners
by `enlarge_eight` and `enlarge_unequal`. N2 is confirmed for the ordinary alpha kinds
by U16 and U24 below, within the sample tolerance. U18 and U19 describe out-of-range
components.

- N1. Under quality `none` and a whole scale factor `k`, each source pixel becomes a `k` by `k` block
  of its own color.
- N2. With `c` a stored color component in 0...1 and `a` the alpha, the source of the composite is
  `S = c` for premultiplied kinds and `S = c * a` for straight ones; `Sa = a`, or 1 for a kind without
  alpha. Under `normal`, `R = S + D (1 - Sa)` as in `BitmapContext/normal_blend`. A global alpha `g`
  multiplies both S and Sa.

## How the probes are to record

- Destination: RGBA, 8 bits, device RGB, `premultipliedLast`, at most 64 by 64 pixels, automatic
  stride, unless the probe is about the format. Stored bytes divided by 255 are recorded as
  `.sample`. Row 0 in memory is the top, the highest y (`BitmapContext/row_order`).
- Sources are made from bytes the probe states, never from a file. They are in the same
  color space as the destination unless the probe is about the space.
- `interpolationQuality` is set to `.none` and `shouldInterpolate` is `false`, unless the probe is
  about them.
- **Away from edges** means: the center of the sampled pixel is at least 1.5 pixels from every edge
  of the image, the clip and the tiles, and of every boundary between differently colored source
  pixels as drawn. At equal size a color therefore fills a block of at least 4 by 4 source pixels.
  Enlarged by 8, a single source pixel is enough.
- Every drawing probe also samples a point the image does not cover.
- **Image G**, for geometry: 4 columns by 3 rows of opaque cells. With column `i` from the left and
  row `j` from the first row in memory, the bytes are `(40 + 60 i, 30 + 90 j, 200 - 50 i, 255)`, all
  different. `G1` has one pixel per cell (4 by 3), `G4` has 4 by 4 pixels per cell (16 by 12).
  All twelve cells are sampled, so that mirroring, rotation and a shift by a cell show.
- **Backdrops**: opaque `(0.8, 0.2, 0.4, 1)`, translucent with the same color and alpha 0.5, and
  untouched (transparent), painted as three bands under one image with `normal`.

## Questions posed for the oracle

The type and the state
- U1. The raw values of the five cases of `CGInterpolationQuality`, and the text of
  `debugDescription` and of `String(describing:)` of each. No rule generates them: record the
  domain whole. `init(rawValue:)` with -1, 5 and 1000: nil, or a value that returns the number.
  The reflected name of the type: under `CoreGraphics` or `__C`.
- U2. The oracle compiler rejected each of the three conformances listed in [IQ]: `Encodable`,
  `Decodable` and `CustomDebugStringConvertible`. Individual runtime conformance checks and the
  conditional array conformance checks are answered below. JSON encoding of an array of cases cannot
  be compiled under the pinned SDK.
- U3. `interpolationQuality` of a new bitmap context; what is read after setting each case; what is
  read after setting the raw value 1000, if U1 gives such a value. After save, set `high`, restore
  from `none`: `none` if the value is in the state, as [iq] says. Whether a transparency layer changes it.

Placement at equal size and enlarged
- U4. Which image row is at the top. `G4` in (8, 8, 16, 12): row 0 of the image at the highest y, or
  at the lowest.
- U5. N1: `G1` enlarged by 8 in (8, 8, 32, 24), and by 8 and 4 in (8, 8, 32, 12). Besides the block
  centers, sample at 1.5 pixels inside the block's corners: an interpolation shows there first.
- U6. Whether the CTM and the rectangle give the same result: `G1` in (1, 1, 4, 3) under
  `scaleBy(x: 8, y: 8)` against (8, 8, 32, 24) without it.
- U7. Which setting decides. Source: one row of two opaque pixels, black then white, in
  (8, 8, 32, 16). Without interpolation every pixel of the left half is 0 and of the right half 1; a
  linear one gives about 0.34 at 2.5 pixels left of the middle and 0.66 at 2.5 right of it. Four
  combinations, recorded at those points and at the block centers: `.none` with `shouldInterpolate`
  false and true, and `.default` and `.high` with it false. Those with `.default` or `.high` and
  `true` are not probed here (below).
- U8. Whether the quality changes anything at equal size: `G4` under each of the five cases, with
  `shouldInterpolate` true.

Reduced by whole factors
- U9. Which source pixel is taken under `none`, or whether the pixels are averaged. The source repeats a
  cell of `k` by `k` different pixels, so that the destination is one color over 8 by 8 pixels. The
  component values are chosen so that no average equals a value in the cell:
  - `k` = 2: first row red, green; second row blue, white (all opaque). The average is mid gray.
  - `k` = 3: the red byte is 20, 60, 220 by column, the green byte 20, 60, 220 by row, blue 128. The
    average is 100 in both.
  - `k` = 4: red by column and green by row 20, 80, 140, 200, blue 128. The average is 110.
  - unequal: 4 in x and 2 in y with the `k` = 4 cell changed so that green is 20 and 80 on
    alternate rows; the destination is then one color. The average is 110 in red, 50 in green.
  - `k` = 2 and 4 again under a flipped CTM: the chosen pixel stays the same one of the cell, or is the
    mirrored one.

Rectangles
- U10. Negative width, negative height and both, for the rectangle that standardizes to
  (8, 8, 32, 24), with `G1`: the same as standardized, mirrored, or nothing.
- U11. Zero width, zero height, `.zero`, `.null` and `.infinite`: nothing painted, or something. A
  rectangle with a NaN origin, and one with an infinite width: one probe each, as a call may end the process.
- U12. A rectangle that reaches outside the bitmap on the left and below by whole cells: the
  visible cells are those of N1, unshifted.

Transforms
- U13. `G1` in (8, 8, 32, 24) of a 48 by 48 bitmap under each of: a flip of y about the bitmap,
  a flip of x, both, a rotation by 90 degrees either way, and a transposition (a = 0, b = 1, c = 1, d = 0).
  The cells are those that the CTM maps to the samples.
- U14. `G1` enlarged by 12 and rotated by 30 degrees about the middle of the bitmap, and under a
  shear (c = 0.5): the cell centers, mapped by the CTM and at least 1.5 pixels inside the cell, have
  the cells' colors.
- U15. A CTM with a zero scale on one axis: nothing is painted, and drawing works again after a restore.

Alpha kinds and formats
- U16. N2 for each format below over the three backdrops, with the source pixels of the next list. The
  names F1 to F24 are the rows of the table in [CGImage.md](CGImage.md); all rows there with an image are here.
  - RGB, 8 bits: F2, F3, F4, F5, F6, F7, F8, F9, F10, and F19 (sRGB).
  - Gray: F1, F15 premultiplied and straight, F17 with 1, 2 and 4 bits, F18, F20.
  - Wider and packed: F12, F13, F14, F11 and F21 (5 bits), F22 with 5 bits per component (565), F23
    with each skip case.
  - `alphaOnly` (F16) has no image: `CGImage/format_alpha_gray` records nil.
- Source pixels for U16, as color `(r, g, b)` before premultiplication and alpha: `(0.2, 0.6, 1)`
  at 1; the same at 0.6; the same at 0.2; and alpha 0 with color bytes 0. For gray use 0.3 in place
  of the color. For the kinds without alpha use three opaque colors, and for the skip kinds give the
  unused byte the values 255, 128 and 0: it changes nothing if it is ignored.
- U17. Straight kinds with alpha 0 and color bytes 255: nothing painted if N2 holds.
  `straight_zero_alpha`, `straight_zero_alpha_argb` and `straight_zero_alpha_gray` cover
  RGB alpha last, RGB alpha first and gray alpha last over all three backdrops.
- U18. Premultiplied kinds with color above alpha, bytes (200, 100, 50) at alpha 100: whether the color
  is limited to the alpha, or the formula is applied to the bytes as they are. Over the opaque
  backdrop, over `(0, 0, 0, 1)` and over nothing; the same for `premultipliedFirst`.
- U19. Floating-point samples outside 0...1 (F13 with 1.5 and -0.5 in an opaque pixel, and with alpha
  1.5): limited before or after the composite. Draw them over the opaque backdrop with global alpha 0.5:
  1.5 gives S = 0.5 if limited first and 0.75 if not.
- U20. How reduced depths become bytes: 5-bit values 1, 15 and 30, 6-bit green 1, 31 and 62, 2-bit 1
  and 2, 4-bit 7, over nothing. `v / (2^n - 1)` against `v * 2^(8 - n)`: 15 of 5 bits is 123 or 120,
  beyond the tolerance.
- U21. The decode array takes effect in drawing [Qimg]: gray `[1, 0]`; gray `[0.25, 0.75]`; RGB with
  `noneSkipLast` and `[1, 0, 0, 1, 0, 0.5]`; and `[1, 0, 1, 0, 1, 0]` with `premultipliedLast` at alpha 0.6,
  where the mapping before and after removing the alpha gives different colors, as does no mapping.
- U22. Other destinations: `G4` and the half-alpha source of F3 in `premultipliedFirst` with
  `byteOrder32Little`, and in `noneSkipLast`, the fourth byte included.
- U23. Cropped and copied images: `G4` cropped to the cells 1...2 by 1...2 and enlarged by 4; a
  `makeImage()` snapshot with translucent content; a 1-bit gray image cropped at an x inside a byte and
  enlarged by 8 over three rows. For the last, `CGImage/crop_bit_three_rows` records bytes that do not
  follow the source rows: whether the drawn pixels are those of the source or of these bytes.

State that acts on the image
- U24. Global alpha 0.5 with an opaque source, with alpha 0.6, and with a kind without alpha: N2.
- U25. The fill color does not act on an image that is not a mask: `G4` with a red translucent fill color.
- U26. The clip limits the image: a rectangle that cuts `G1`, enlarged by 8, inside cells, and two
  intersected clips.
- U27. The current path: `isPathEmpty` after `draw` with a path begun before. Filling discards the path;
  no page says whether drawing an image does. The same for a tiled draw.
- U28. An image mask drawn by itself: 8 bits with samples 0, 64, 128, 255 and 1 bit with 0 and 1,
  under fill colors `(0.2, 0.6, 1, 1)` and the same at alpha 0.5, over the opaque backdrop and over
  nothing. Expected: fill color with alpha times `1 - v / max`. Also with decode `[1, 0]`, and with
  global alpha 0.5. Its row order is that of U4 or not: `mask_row_order` samples all nine
  cells of a 3-by-3 mask with distinct sample values in memory order, from top to bottom
  in the destination.

Blend modes
- U29. Every one of the 28 modes of `CGBlendMode`: an image with three cells of the color
  `(0.95, 0.7, 0.8)` at alpha 1, 0.6 and 0 (`premultipliedLast`), over backdrops
  `(0.05, 0.9, 0.7)` at alpha 1, 0.5 and 0, hence nine samples. The candidate is the rule of
  [BlendModes.md](BlendModes.md) for the mode, which its goldens record for filled rectangles
  with the same colors.
- U30. Reach of a mode: whether `clear`, `copy`, `sourceIn`, `sourceOut`, `destinationIn` and
  `destinationAtop` change pixels outside the image's rectangle. Fills do not (`copy_alpha_grid` and its
  like) and transparency layers do, up to the clip (`copy_group_reach`). Sample one point in the
  clip outside the image, and one outside the clip.
- U31. The same six modes at the cell of alpha 0 inside the rectangle: the backdrop replaced as the formula says,
  or untouched as if nothing were painted there.
- U32. Modes with global alpha 0.5 for `copy`, `multiply`, `sourceIn` and `plusLighter`; `copy` with a
  source without alpha; and `multiply` with a straight source (F5), against F3 with the same color.

Tiling
- U33. `draw(image, in: rect)` and `byTiling: false` give the same samples.
- U34. Phase: `G4` tiled with (20, 12, 16, 12) over a 64 by 64 bitmap: copies at every multiple of the
  size from the origin, in all four directions. The same phase for the origin (20 - 160, 12 + 120).
  Expected from [draw]; sample cells in at least one copy on each side.
- U35. Scaled tiles: `G1` with (4, 4, 32, 24), and reduced by 2 with the `k` = 2 source of U9.
- U36. A clip of two separate rectangles: copies in both, none between them, the same phase in both.
- U37. Tiling under a flip of y, under a scale by 2, and under a rotation by 90 degrees: the
  copies are those of U34 mapped by the CTM.
- U38. Negative sizes: (20 + 16, 12 + 12, -16, -12): tiles as for the standardized rectangle,
  mirrored, or nothing.
- U39. Tiles of zero width, of zero height, `.null` and `.infinite`: nothing painted, or something. One
  probe each, in a 16 by 16 bitmap, as a call may end the process or not return.
- U40. Translucent tiles (alpha 0.6) over the three backdrops, with global alpha 0.5, and under
  `copy` and `multiply`: each point painted once, as by a single copy. With `copy` and a tile that has a
  transparent cell, the cell replaces the backdrop or not (U31).
- U41. An image mask tiled: the fill color in every copy. `mask_tile` samples neighboring
  horizontal and vertical copies inside the clip, over the three backdrops, with an
  additional sample outside the clip in each band.

## Oracle answers to the numbered questions

All sample tuples expressed as bytes below are the normalized golden samples multiplied
by 255 and rounded. These observations apply to the inputs of the questions above.

### Type and state

- U1. Default, none, low, medium, high have raw values 0, 1, 2, 4, 3, all round-trip
  (`quality_raw_values`). The raw initializer accepts all tested unnamed values
  (-1, 5, 1000) unchanged (`quality_invalid_raw`), consistent with an open raw-value
  domain. `quality_descriptions` gives `CGInterpolationQuality(rawValue: n)` and
  `__C.CGInterpolationQuality(rawValue: n)` for description and debug respectively
  with those five numbers. The reflected name is `__C.CGInterpolationQuality`
  (`quality_reflected_name`).
- U2. The three runtime checks for CustomDebugStringConvertible, Decodable and
  Encodable in `compile_CGInterpolationQuality_conforms_*` all record false, contrary
  to the [IQ] conformance list. Both array checks also return false (`quality_codable`).
- U3. Initial raw value 0, all five named values read back unchanged, and 1000
  reads back as -24 (`quality_state`), consistent with signed 8-bit truncation.
  Restore returns 1 (`quality_saved_state`). Inside and after a transparency layer
  the value is 2 (`quality_transparency_layer`).

### Placement, reduction and rectangles

- U4. Row 0 is at highest y. `equal_size` samples from low to high y and
  records green bytes 210, 120, 30, four of each.
- U5. N1 holds at all three points per cell in both enlargements
  (`enlarge_eight`, `enlarge_unequal`).
- U6. The cell centers and outside sample agree for CTM and rectangle scaling
  (`scale_ctm`, `enlarge_eight`).
- U7. At the four in-image points `interpolation_none_false` and
  `interpolation_none_true` give gray bytes 0, 0, 255, 255.
  `interpolation_default_false` and `interpolation_high_false` both give
  0, 63, 192, 255. Default and high interpolate even when shouldInterpolate
  is false, contrary to a literal reading of [should]. The proposed linear
  values in U7 do not match these recorded values.
- U8. All five levels return the same twelve cell colors and transparent outside
  sample (`equal_quality_default`, `equal_quality_none`, `equal_quality_low`,
  `equal_quality_medium`, `equal_quality_high`).
- U9. The selected pixel is at zero-based column and memory row floor(k/2)
  for each tested factor. The 2-by-2 cell gives white (1,1), the 3-by-3 cell gives
  (60,60,128) (1,1), the 4-by-4 cell gives (140,140,128) (2,2), and the
  4-by-2 cell gives (140,80,128) (2,1). The flipped 2-by-2 and 4-by-4 cases
  choose the same pixel. Goldens: `reduce_2_2_false`, `reduce_2_2_true`,
  `reduce_3_3_false`, `reduce_4_2_false`, `reduce_4_4_false`, `reduce_4_4_true`.
- U10. All three draw as standardized (`negative_width`, `negative_height`,
  `negative_both`).
- U11. All calls return with transparent samples throughout (`zero_width`,
  `zero_height`, `zero_rect`, `null_rect`, `infinite_rect`, `nan_origin`,
  `infinite_width`).
- U12. The visible cells are unshifted, columns 1...3 of memory rows 1 and 0
  (`outside_bitmap`).
- U13. All six transforms give the original cell colors at the CTM-mapped
  centers (`flip_y`, `flip_x`, `flip_both`, `rotate_clockwise`,
  `rotate_counterclockwise`, `transpose`).
- U14. The cell colors survive rotation and shear at the mapped centers
  (`rotate_thirty`, `shear`).
- U15. The singular sample is transparent, the restored sample is
  (40,210,200,255) and its outside sample transparent (`singular_transform`).

### Formats and alpha

- U16. All drawing format probes record exists true. The RGB alpha formats
  (`format_rgba`, `format_argb`, `format_bgra`, `format_rgba_big`,
  `format_straight_rgba`, `format_straight_argb`, `format_srgb`,
  `format_rgba16`, `format_rgba_float`, `format_rgba_half`) agree with N2.
  The 0.6-alpha pixel over opaque, translucent and untouched bands gives
  (113,112,194,255), (72,102,173,204), (31,92,153,153) respectively.
  Gray alpha formats `format_gray_alpha` and `format_gray_straight` likewise
  agree, giving (128,66,87,255), (87,56,66,204), (46,46,46,153).
  `format_rgb24`, `format_skip_first`, `format_skip_last` and
  `format_rgb101010_noneSkipFirst` give opaque RGB (51,153,255), (153,51,102),
  (204,102,51), (0,0,0) over every band. The packed words in
  `format_rgb101010_noneSkipLast` give (13,102,191), (38,140,89), (51,217,140),
  (0,0,0), all opaque. Gray without alpha is opaque with equal RGB channels
  (`format_gray8`, `format_gamma_gray`: 77,153,0,255; `format_gray16`:
  77,152,0,255). Lower depths and packed formats are detailed in U20.
- U17. All three preserve the backdrop at the nonzero-color, zero-alpha cell
  (`straight_zero_alpha`, `straight_zero_alpha_argb`, `straight_zero_alpha_gray`).
- U18. Both premultiplied kinds retain stored color above alpha and clamp the
  composite to the byte range. The samples over opaque, black and untouched
  are (255,131,112,255), (200,100,50,255), (200,100,50,100) respectively
  (`above_alpha_premultipliedFirst`, `above_alpha_premultipliedLast`).
- U19. Samples agree with limiting float components to 0...1 before global alpha
  and compositing. The first pixel gives (230,25,115,255) over opaque and
  (128,0,64,128) over untouched; alpha 1.5 gives (64,64,64,128) over untouched
  (`float_outside_range`).
- U20. Samples agree with full-range expansion to 0...255. The 5-bit triplet
  1,15,30 gives 8,123,246 (`format_packed555`, `format_rgb555`);
  6-bit 1,31,62 gives 4,125,250 (`format_packed565`). The 2-bit 1,2 gives
  85,170 (`format_gray2`); 4-bit 7 gives 119 (`format_gray4`); 1-bit 0,1
  gives 0,255 (`format_gray1`).
- U21. `decode_gray_invert` gives gray 255,178,102,0. `decode_gray_range`
  gives 0,27,179,255, consistent with expanding [0.25,0.75] to [0,1] and
  clipping. `decode_rgb_skip` inverts red, leaves green, and expands the
  blue pair [0,0.5] to [0,1], yielding (204,153,255), (102,51,204),
  (51,102,102), (255,0,0). `decode_premultiplied` agrees with undoing
  premultiplication, inverting each channel, then premultiplying again:
  (31,92,153,153) becomes (122,61,0,153) over untouched, with zero alpha
  remaining transparent.
- U22. BGRA stores reversed RGB byte order with alpha last; the half-alpha
  sample is (128,77,26,128) (`destination_bgra`). The skip-last destination
  stores (26,77,128,128), including the fourth byte, and an untouched
  pixel has all four bytes zero (`destination_skip_last`).
- U23. The cropped grid draws the four selected colors (`cropped_grid`).
  The snapshot draws (26,77,128,128) (`snapshot_image`). The 1-bit crop draws
  the original source bits in the selected rows: top to bottom 01000, 11100,
  10000 (`cropped_bit_image`), although the identical crop in
  `CGImage/crop_bit_three_rows` reports just two provider bytes 68,136.

### State and masks

- U24. N2 holds. Over untouched, samples of (0.2,0.6,1) are (26,77,128,128)
  for both opaque and no-alpha sources and (16,46,77,77) for the 0.6-alpha
  source (`global_alpha_opaque`, `global_alpha_no_alpha`,
  `global_alpha_translucent`); the other bands agree with the formula.
- U25. The original cell colors survive the fill color setting (`fill_color`).
- U26. Both clip tests give the same two surviving cell colors and other
  samples transparent (`clip_image`, `intersected_clips`).
- U27. Plain drawing retains the path (`path_retained_false`, empty=false).
  Tiled drawing discards it (`path_retained_true`, empty=true).
- U28. Inverse alpha multiplies fill alpha and global alpha. Over untouched,
  the 8-bit mask gives alpha bytes 255,191,127,0 (`mask_eight`). With one
  bit, 0 paints fully and 1 leaves the backdrop intact (`mask_one`).
  Fill alpha and global alpha 0.5 both give 128,96,64,0
  (`mask_fill_alpha`, `mask_global_alpha`). Decode [1,0] reverses coverage
  to 0,64,128,255 (`mask_decode`). As in U4, row 0 is at the top:
  `mask_row_order` gives alpha 255,223,191,159,127,95,63,31,0 from top to bottom.

### Blend modes

- U29. The nine in-image samples per mode agree with the filled-rectangle
  compositing rules of BlendModes within the sample tolerance. The goldens are
  `blend_normal`, `blend_multiply`, `blend_screen`, `blend_overlay`,
  `blend_darken`, `blend_lighten`, `blend_colorDodge`, `blend_colorBurn`,
  `blend_softLight`, `blend_hardLight`, `blend_difference`, `blend_exclusion`,
  `blend_hue`, `blend_saturation`, `blend_color`, `blend_luminosity`,
  `blend_clear`, `blend_copy`, `blend_sourceIn`, `blend_sourceOut`,
  `blend_sourceAtop`, `blend_destinationOver`, `blend_destinationIn`,
  `blend_destinationOut`, `blend_destinationAtop`, `blend_xor`,
  `blend_plusDarker`, `blend_plusLighter`. For instance the last two over
  alpha 0.5 with source alpha 0.6 give (125,196,185,255) and (151,222,211,255),
  matching the samples cited in BlendModes.
- U30. All six leave the sampled backdrop unchanged outside the rectangle,
  both inside and outside the clip (`blend_clear`, `blend_copy`,
  `blend_sourceIn`, `blend_sourceOut`, `blend_destinationIn`,
  `blend_destinationAtop`).
- U31. All six replace the backdrop with transparent black in the alpha-zero
  cell (same six goldens as U30).
- U32. The alpha 0.5 cases agree with composing with the scaled source
  (`blend_alpha_copy`, `blend_alpha_multiply`, `blend_alpha_sourceIn`,
  `blend_alpha_plusLighter`). For the 0.6-alpha cell over untouched,
  copy, multiply and plusLighter give (73,54,61,77), sourceIn gives transparent
  black. Copy without alpha yields opaque samples in all bands
  (`blend_copy_no_alpha`); multiply with straight alpha matches premultiplied
  (`blend_multiply_straight`, `blend_multiply`).

### Tiling

- U33. The center and outside samples agree for explicit false and the omitted
  argument (`explicit_false`, `enlarge_eight`).
- U34. The phase agrees with [draw]. `tile_phase` and `tile_distant_phase`
  have the same 256 samples cycling through four columns and three rows.
- U35. Enlarged tiles repeat the cell colors at the enlarged spacing
  (`tile_enlarged`); reduced tiles are all white, as in U9 (`tile_reduced`).
- U36. Both clip rectangles contain tiles with the same phase, with the gap
  transparent (`tile_clip`).
- U37. All three CTMs map the tile copies as predicted (`tile_flip`,
  `tile_scale`, `tile_rotation`).
- U38. The negative sizes give the same phase and colors as standardized
  (`tile_negative`, `tile_phase`).
- U39. All four return with transparent samples (`tile_zero_width`,
  `tile_zero_height`, `tile_null`, `tile_infinite`).
- U40. Neighboring copies agree with single-copy compositing within byte rounding.
  Over untouched the samples are (31,92,153,153) for normal and multiply and
  (16,46,77,77) with global alpha 0.5 (`tile_translucent_normal`,
  `tile_translucent_multiply`, `tile_translucent_alpha`). Copy replaces the
  backdrop with (31,92,153,153) or transparent black according to the tile cell,
  preserving samples outside the clip (`tile_translucent_copy`).
- U41. `mask_tile` agrees with direct mask drawing in U28 within one byte.
  Neighboring copies give identical samples for the same cell in each band,
  and outside the clip the backdrop is unchanged.

### Filters used by the target

`none` takes the source pixel under the destination center, as U5 and U9 show. `default` and `high`
enlarge with the phase staircase of `QuartzCore/LayerContents/interpolation_linear_high` and
`magnification_linear`, which agrees with the two points of `interpolation_default_false` and
`interpolation_high_false`, and reduce as `UIKit/UIImageView` Q13 records for layer rendering.
[iq] lets a context support fewer levels than it names, so `low` and `medium` use the same filters in `draw(_:in:byTiling:)`. Layer rendering keeps the
rules and traps of the LayerContents memo.

## Ended the process

The public drawing goldens record returning calls, including the invalid rectangles above.

## Holdout coverage

The holdout repeats public behaviors with different raw inputs, source colors or backdrops:
quality values and saved state, placement and whole-factor scaling, flips, rotation, shear,
negative rectangles and clipping by the bitmap, interpolation settings, alpha and packed
formats, decode, global alpha and blend modes, tile placement and clipping, masks,
cropped images and bitmap snapshots. The public observations above establish the baseline.

## Not probed

Remaining questions beyond the observations above; each point names inputs that would settle it.

- **The interpolation filters.** What `low` and `medium` compute when the image is scaled. Inputs:
  a two-pixel black and white source, and one white column among black ones, each enlarged by 16 and
  reduced by 4 with `draw(_:in:)`, under each of the five qualities with `shouldInterpolate` false
  and true, recorded as whole rows.
- **Reduction through a context draw.** What `default` and `high` compute with `byTiling` false and
  true. Inputs: a 32-wide column pattern drawn at widths 8 and 11, with `shouldInterpolate` false and
  true, plain, under a rotation by 90 degrees and tiled, recorded as whole rows.
- **Taps at edges.** Whether an interpolated tile takes its neighbors across the seam or clamps at
  the image edge. Input: a two-pixel black and white tile enlarged by 16 under `default` with
  `byTiling: true`, recorded as a whole row.
- **Unnamed blend modes.** Whether an image drawn after `setBlendMode` with the raw value -1, 28 or
  1000 composites as under `normal`, as `CoreGraphics/BlendModes/invalid_mode_*` record for other
  drawing. Inputs: an opaque and a translucent image over an opaque and a translucent backdrop,
  sampled inside and outside the rectangle.
- **Unnamed qualities.** Which filter an enlarged or reduced draw takes under the raw value -1, 5
  or 100. Inputs: the sources of the first point, recorded as whole rows.
- **Layer images outside the observed cases.** `CALayer.render(in:)` of a layer's contents into a
  context under `multiply` or `sourceIn` over an opaque backdrop, and of a blurred layer through a
  context scaled by 2 or translated by half a point, recorded as whole rows.
- **Blend modes into skip-alpha bitmaps.** What an image drawn under a mode other than `normal` and
  `copy` gives in a `noneSkipFirst` or `noneSkipLast` context, and so whether the unused fourth byte
  counts as destination alpha. Inputs: an opaque and a translucent image under `multiply`,
  `destinationOver` and `sourceIn`, over a zeroed bitmap and over an opaque fill, recording all four
  bytes.
- **Edges.** The coverage of an image's outer edge at fractional positions and under rotation, the pixel
  chosen on a boundary between source pixels, seams between tiles, and the effect of
  `setShouldAntialias(_:)`. `G1` enlarged by 8 at x offsets of 1/8, recorded as whole rows.
- **Fractional factors**, such as 4 pixels in 10: which destination pixels go to which source
  pixel. Whole rows of distinct pixels under `none`.
- **Exact bytes.** The rounding of `c * a` for straight kinds and of 16-bit and float samples. All 256 by
  256 pairs of byte and alpha; the tolerance of 2/255 does not require it.
- **Other color spaces.** An RGB image in a gray or CMYK context, a Display P3 or CMYK image in an RGB one,
  and the effect of the rendering intent. `G4` with each pair of spaces.
- **When the pixels are read.** A provider on memory that changes after the image is made, or between two
  draws of one image: `CGImage/memory_image_true` shows that the provider's data follows the change,
  not whether drawing does. Draw before and after the change.
- **A snapshot drawn into its own context**, its rectangle overlapping the source region.
- Contexts of 16 bits or float components as the destination, with samples above 1.

## Unscaled draw cost

For an axis-aligned, whole-pixel one-to-one mapping without color conversion
or a shadow, a fully covered row of 8-bit samples can stay in byte arithmetic
under normal blending at alpha 1.
Matching opaque bytes can be copied. Straight samples are premultiplied before
source over. A partly covered row still goes through the previous sampler and
compositor. The differential test compares the entire bitmap, including row
padding, across byte orders, alpha kinds, flips, offsets and clips. This
comparison preserves Nashi's previous arithmetic and does not measure the oracle.

On item-start main (`a8b2eb35cbe`, full build), an upright 1206 × 2622
straight-alpha sRGB image drawn over an sRGB bitmap took 1.276 s of processor
time, virtually all inside `drawImage`. Alternating builds at a one-minute
load of 59–62, the new byte path took 8.2 ms for that layout, using the
smallest of three draws per run. The existing premultiplied paths measured
22 ms for RGBA and 8.4 ms for BGRA on the same baseline. The full-build test
holds a 100 ms bound for all three layouts.

For the first `nashi screenshot` of the full screen in
`Tests/NashiBuildTests/SwiftUIFrameCost.swift` on that baseline, five
`drawImage` calls used 35 ms of the app's 1390 ms of processor time (2.5%),
at a one-minute load of 47. The profile used thread CPU timers around
`drawImage` and process CPU time from launch through the screenshot.
