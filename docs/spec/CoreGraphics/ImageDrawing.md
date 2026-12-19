<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/ImageDrawing

Spec memo for drawing a `CGImage` into a bitmap `CGContext` with `draw(_:in:byTiling:)`
(PROMPT.md §7.6 step 2, a baseline area: nothing under `Sources/`). Documentation statements are
own-words summaries of the cited pages.

State of this memo (2026-12-19): the oracle has not run for this area. Everything under
"Unspecified" is open. Observations quoted from other areas name their golden.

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

Derived here, not stated by a page. They are what the probes compare the open points with.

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

## Unspecified: confirm with a probe

The type and the state
- U1. The raw values of the five cases of `CGInterpolationQuality`, and the text of
  `debugDescription` and of `String(describing:)` of each. No rule generates them: record the
  domain whole. `init(rawValue:)` with -1, 5 and 1000: nil, or a value that returns the number.
  The reflected name of the type: under `CoreGraphics` or `__C`.
- U2. The oracle compiler rejected each of the three conformances listed in [IQ]: `Encodable`,
  `Decodable` and `CustomDebugStringConvertible`. Individual runtime conformance checks and the
  conditional array conformance checks await goldens. JSON encoding of an array of cases cannot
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

A call that ends the process is recorded only as such, with its precondition and the neighboring
inputs that return.

## Holdout coverage

The holdout repeats public behaviors with different raw inputs, source colors or backdrops:
quality values and saved state, placement and whole-factor scaling, flips, rotation, shear,
negative rectangles and clipping by the bitmap, interpolation settings, alpha and packed
formats, decode, global alpha and blend modes, tile placement and clipping, masks,
cropped images and bitmap snapshots. The oracle has yet to establish the observations.

## Not probed

Unspecified as well; each point names the inputs that would settle it.

- **The interpolation filters.** What `default`, `low`, `medium` and `high` compute when the image is
  scaled and may be interpolated. The two-pixel source of U7 and a single white pixel among black ones,
  enlarged by 16 and reduced by 4, with `shouldInterpolate` true, sampled along a row under
  each quality, would show the filter's shape. The goal of this area is quality `none`.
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
