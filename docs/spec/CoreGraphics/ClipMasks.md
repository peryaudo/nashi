<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/ClipMasks

Spec memo for masking with images: clipping a bitmap `CGContext` with `clip(to:mask:)`, and drawing the
images that `CGImage.masking(_:)` and `CGImage.copy(maskingColorComponents:)` return. The target
implements them in `Sources/CoreGraphics/ImageMasking.swift`; what it does not do, and what still
differs, is in `docs/known-gaps/CoreGraphics/ClipMasks.md`. Documentation statements are own-words
summaries of the cited pages.

State of this memo (2026-12-19): Public oracle goldens for the area are recorded.
The numbered answers below qualify the documented behavior and derived hypotheses.

## Sources

Fetched 2026-12-19, at most one page per second (for the reference pages, their DocC data). `CG` is
`https://developer.apple.com/documentation/coregraphics`.

| Tag | Page |
|---|---|
| [clip] | CG/cgcontext/clip(to:mask:) |
| [masking] | CG/cgimage/masking(_:) |
| [color] | CG/cgimage/copy(maskingcolorcomponents:) |
| [mask] | CG/cgimage/init(maskwidth:height:bitspercomponent:bitsperpixel:bytesperrow:provider:decode:shouldinterpolate:) |
| [ismask] | CG/cgimage/ismask |
| [Qimg] | https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d/dq_images/dq_images.html, "Masking Images" |

## Scope

Three members, each entered in `api-docs/CoreGraphics.json` under the area that owns its type (ADR-0186).
The entries and their compile probes, with goldens, were there before this memo; the area has no entries of its own.
Area-local compile probes repeat these three signature checks for this baseline run.

| Member | Type | Area of the entry | Compile probe |
|---|---|---|---|
| `CGContext.clip(to:mask:)` | `(CGContext) -> (CGRect, CGImage) -> Void` | `CoreGraphics/CGContext` | `CoreGraphics/CGContext/compile_CGContext_clip_to_mask` |
| `CGImage.masking(_:)` | `(CGImage) -> (CGImage) -> CGImage?` | `CoreGraphics/CGImage` | `CoreGraphics/CGImageInventory/compile_CGImage_masking` |
| `CGImage.copy(maskingColorComponents:)` | `(CGImage) -> ([CGFloat]) -> CGImage?` | `CoreGraphics/CGImage` | `CoreGraphics/CGImageInventory/compile_CGImage_copy_maskingColorComponents` |

Elsewhere: image masks and images as values ([CGImage.md](CGImage.md)); an image mask drawn by itself
and the placement of images ([ImageDrawing.md](ImageDrawing.md)); path and rectangle clips
([BitmapContext.md](BitmapContext.md)) and their edges ([EdgeCoverage.md](EdgeCoverage.md)); the blend
formulas ([BlendModes.md](BlendModes.md)); shadows cast by partly transparent images
([Shadows.md](Shadows.md)); the `mask` of a `CALayer` (QuartzCore).

## Words

- **Image mask**: an image made by the initializer of [mask]; its `isMask` is true [ismask].
- **Gray mask**: an ordinary image in the device gray space without alpha, used as a mask.
- **S**: a mask sample scaled to 0...1. **Coverage m**: how much is let through at a point.

## Documented behavior

The sense of a sample [clip] [masking] [mask] [Qimg]
- D1. Gray mask: m = S. A sample of 0 lets nothing through, the largest sample everything.
- D2. Image mask: m = 1 - S, the opposite.
- D3. A sample of n bits is scaled by 1 / (2^n - 1). Image masks have 1, 2, 4 or 8 bits. [mask]

`clip(to:mask:)` [clip] [Qimg]
- D4. The mask is mapped to the rectangle, and the clip there is multiplied by m. It joins the clip
  that is already in force; it does not replace it.
- D5. A mask that is not an image mask is to be in the device gray space, without alpha, and not itself the
  result of either kind of masking. No page says what happens otherwise.
- D6. It limits all drawing that follows, not only that of images.

`masking(_:)` [masking] [Qimg]
- D7. The result is an image that is composited with m as an additional alpha.
- D8. A mask of another size than the image is scaled to the image.
- D9. The mask has the restrictions of D5. The image that is masked may not be an image mask, nor carry a
  masking color. [Qimg] The result is optional; no page says for which arguments it is nil.

`copy(maskingColorComponents:)`
- [color] shows the declaration and no text. D10 to D13 are what [Qimg] says of the C function of the same purpose.
- D10. The array holds a minimum and a maximum for each color component, in the order of the components:
  twice as many numbers as the space has components. Alpha has no pair.
- D11. A pixel is left out when *every* component lies in its range, both ends included. What was
  there before then shows through. Equal ends choose one color.
- D12. For integer samples the numbers are in sample units, 0...2^n - 1; for floating-point samples
  they are component values.
- D13. The image may not be an image mask, nor the result of either kind of masking.

### Expected values

Derived here from the cited documentation; confirmed or qualified by the oracle answers below.

- N1. Under `normal`, with premultiplied source P and source alpha Pa after the global alpha, and
  backdrop D, a coverage m gives `R = m P + D (1 - m Pa)`. It does not matter for `normal` whether m
  scales the source or interpolates between D and the composite; U12 is about modes where it does.
- N2. Several coverages multiply: masks with one another and with path clips, as
  path clips do among themselves ([EdgeCoverage.md](EdgeCoverage.md)).
- N3. A masked image of either kind has the placement and the scaling that
  [ImageDrawing.md](ImageDrawing.md) records for an image: the first row in memory at the highest y
  (its U4), and under quality `none` whole blocks at whole factors (its U5).

## How the probes are to record

- Destination: RGBA, 8 bits, device RGB, `premultipliedLast`, at most 64 by 64 pixels. Stored
  bytes divided by 255 are recorded as `.sample`. The pixel whose lower-left corner is `(x, y)` in the
  untransformed space is at row `height - 1 - y`, column `x`.
- `interpolationQuality` is `.none`, and `shouldInterpolate` is `false` for images and masks, unless the
  probe is about them.
- **Away from edges**: the center of each sampled pixel is at least 1.5 pixels from every edge of the
  rectangle, the clip and the image, and from every boundary between mask or image cells as drawn.
- Each drawing probe also samples a point that nothing should reach.
- **Cells M**: 4 columns by 3 rows of 8-bit samples, `10 + 20 (i + 4 j)` for column `i` from the left
  and row `j` from the first row in memory: 10 to 230, all different and none symmetric to another. One
  pixel per cell. `MG` is the gray mask, `MI` the image mask with these bytes. Mapped to
  (8, 8, 32, 24), a cell is 8 by 8. All twelve cells are sampled, so mirroring and rotation show.
- **Fill W**: white, alpha 1, over the untouched bitmap. The stored alpha byte is then 255 m: the
  mask byte for `MG`, 255 minus it for `MI`.
- **Half**: a mask of one sample 128. m is 128/255 as a gray mask and 127/255 as an image mask.
- **Backdrops**: opaque `(0.8, 0.2, 0.4, 1)`, the same color at alpha 0.5, and untouched.
- Record nil or not with every image that is made, before drawing it.
- A call with an argument the pages rule out may end the process: one probe each for those marked
  **(alone)**.

## Probe inputs and original hypotheses

The candidate alternatives in this section describe the probe design. The oracle
answers that follow resolve them for the recorded inputs.

### `clip(to:mask:)`: values and placement

- U1. D1 and D2: `MG` and `MI` mapped to (8, 8, 32, 24), fill W over the whole bitmap. All
  twelve cells, for value and orientation. Candidates: first row in memory at the highest y, or at the lowest.
- U2. Outside the rectangle. [clip] speaks only of points inside. After U1, samples at (3, 3), (48, 20)
  and (20, 48): nothing is painted there, or everything is. Both kinds of mask: with an image mask
  "nothing in the mask" could mean either.
- U3. D3 for other depths, as a clip: image masks of 1, 2 and 4 bits with every sample value, and gray
  masks of 1, 2, 4 and 16 bits (0, 0x4000, 0x8000, 0xFFFF). `v / (2^n - 1)` against `v * 2^(8 - n)`.
- U4. The decode array `[1, 0]`, on a gray mask and on an image mask with the samples 0, 64, 192, 255: it
  reverses m, or is ignored.
- U5. N1: Half of both kinds, with fills `(0.2, 0.6, 1, 1)` and the same at alpha 0.5, with global
  alpha 1 and 0.5, over the three backdrops.
- U6. The CTM. `MG` mapped to (1, 1, 4, 3) under a scale by 8; to (8, 8, 32, 24) in a 48 by 48 bitmap
  under a flip of y, a flip of x, and a rotation by 90 degrees; and turned by 30 degrees about the
  middle with cells of 12 (sample cell centers). The cells follow the CTM, or stay upright.
- U7. When the CTM applies: clip first, then translate by (16, 0), then fill everything. The mask stays where
  it was in the bitmap, or moves.
- U8. Rectangles with negative width, negative height and both, standardizing to (8, 8, 32, 24): as
  standardized, mirrored, or an empty clip.
- U9. Rectangles of zero width, of zero height, `.zero`, `.null`, `.infinite` **(each alone)**: after the call the clip is
  empty, or as it was. A fill over the whole bitmap after an earlier clip to (8, 8, 48, 48), sampled
  inside and outside that clip. Path clips differ among these cases (`BitmapContext/clip_empty_rect`,
  `BitmapContext/clip_degenerate_rectangles`), so no case follows from another.
- U10. A rectangle that reaches outside the bitmap on the left and below by whole cells: the visible
  cells are unshifted.
- U11. `boundingBoxOfClipPath` after U1, where every m is above 0, and with a mask whose left half
  has m = 0: the rectangle, the part that lets something through, or the box from before the call. Also under a prior
  clip to (16, 16, 40, 40), and after U9.

### `clip(to:mask:)`: how it meets the rest of the state

- U12. How m enters the other blend modes. Candidate **I** interpolates,
  `R = (1 - m) D + m B(P, D)`, as a fill's own edge coverage does
  (`BlendModes/fractional_coverage_global_alpha`); candidate **A** scales the source, `R = B(m P, D)`.
  Backdrop: premultiplied (0.4, 0.1, 0.2, 0.5); source `(0.2, 0.6, 1, 1)`. The values below are for m = 0.5; for Half, use its exact m.

  | Mode | I | A |
  |---|---|---|
  | `clear` | (0.2, 0.05, 0.1, 0.25) | (0, 0, 0, 0) |
  | `copy` | (0.3, 0.35, 0.6, 0.75) | (0.1, 0.3, 0.5, 0.5) |
  | `sourceIn` | (0.25, 0.2, 0.35, 0.5) | (0.05, 0.15, 0.25, 0.25) |
  | `sourceOut` | (0.25, 0.2, 0.35, 0.5) | (0.05, 0.15, 0.25, 0.25) |
  | `destinationIn` | (0.4, 0.1, 0.2, 0.5) | (0.2, 0.05, 0.1, 0.25) |
  | `destinationAtop` | (0.45, 0.25, 0.45, 0.75) | (0.25, 0.2, 0.35, 0.5) |

  One probe per mode, with a filled rectangle, sampling also a cell with m = 0 and one with m = 1. Then
  `copy` and `sourceIn` with a drawn opaque image in place of the fill: images may take another way.
- U13. `clear(_:)` under Half over the opaque backdrop: half of the backdrop stays, all, or nothing.
- U14. Two masks: `MG` mapped to (8, 8, 32, 24), then a gray mask of one row with the samples 64, 128, 192,
  255 on the same rectangle. Product (N2), minimum, or the second alone. The same in the other order, and a gray mask
  followed by an image mask with the same bytes.
- U15. A path clip and a mask, in both orders: the ellipse in (8, 8, 48, 48) with Half mapped to
  (0, 0, 64, 64), and the rectangle (16, 16, 12, 12) with `MG`. Inside both, inside one only, inside neither. An even-odd clip with a
  hole: nothing in the hole.
- U16. Save, mask, restore: a fill afterwards is unlimited. Save, mask, save, second mask, restore:
  the first mask alone is in force. A path clip before the save survives the restore.
- U17. `resetClip()` after a mask, and with a mask set before a save: it removes masks as it removes path
  clips (`BitmapContext/reset_clip`), or only path clips; a restore brings the mask back.
- U18. The current path: `isPathEmpty` after `clip(to:mask:)` with a path begun before. `clip()`
  uses the path up; no page says what this call does.
- U19. The mask acts on every operation: a stroke 8 wide, a linear gradient, a drawn image, an image mask
  drawn with the fill color, and a tiled image, each under Half over the untouched bitmap. Expected N1, once for
  each operation: two equal fills under Half give `1 - (1 - m)^2`.
- U20. Transparency layers. A layer begun after Half is set, with two overlapping opaque
  fills in it: m once for the group, for each fill, or both. Recorded alpha where the fills overlap: m once
  about 0.50; on each fill about 0.75; both about 0.38. And Half set inside the layer: in force until
  the layer ends, or also after it.
- U21. Scaling of a mask in a clip. One row of two gray samples, 0 and 255, mapped to (8, 8, 32, 16),
  with `interpolationQuality` `.none` and `.default`, `shouldInterpolate` false and true: four probes.
  Samples at 2.5 pixels on both sides of the middle and at the block centers. Whether the quality, the
  mask's own flag, both or neither decides; for drawing, the quality alone did at `.default`
  (`ImageDrawing/interpolation_default_false`). And the quality changed between the clip and the fill: which of the two counts.
- U22. Reduction under `none`: a 64 by 64 mask of 2 by 2 cells with the samples 20, 60, 120, 240, mapped to
  (0, 0, 32, 32). One sample of the cell (which), or the average 110.

### `clip(to:mask:)`: masks the pages rule out

Each with a fill W after it. Candidates: the clip is unchanged (fill everywhere), empty (fill nowhere), or
made of some value of the pixel, which the samples then show. **(Each alone.)**

- U23. An opaque RGB image (`noneSkipLast`) with the cells black, white, red, green, blue and mid gray.
  If it acts, the six values show whether one component or a mixture is used.
- U24. An image with alpha: gray `premultipliedLast` with (gray, alpha) bytes (200, 200), (100, 200),
  (0, 200) and (0, 0); and RGB `premultipliedLast` with gray 100 at alpha 200. Gray, alpha, or their
  product or quotient acts.
- U25. A gray image in another space: `genericGrayGamma2_2` and `linearGray` with the samples 64, 128, 192.
  The samples as they are, or converted to device gray.
- U26. A gray mask that is itself masked, by `masking(_:)` and by a color; the inner mask acts or is ignored.

### `masking(_:)`

- U27. N1 and D7: an opaque RGB image of 4 by 3 cells `(40 + 60 i, 30 + 90 j, 200 - 50 i)`, one pixel per
  cell, masked by `MG` and by `MI`, drawn in (8, 8, 32, 24), over nothing and over the opaque backdrop.
- U28. The result as a value: `width`, `height`, `bitsPerComponent`, `bitsPerPixel`, `bytesPerRow`,
  `alphaInfo`, `isMask`, `colorSpace` (nil or the same), and the provider's bytes. The masking shows in none of
  them, or the result has become an image with alpha. The original image draws as before.
- U29. D8: the 4 by 3 image with masks of 1 by 1, 2 by 1, 8 by 6 and 1 by 3 pixels, and a 1 by 1 image with
  `MG`. The last shows whether the mask keeps its own resolution when drawn: twelve values, or one.
- U30. An image with alpha of its own, `(0.2, 0.6, 1)` at 1, 0.6 and 0, kinds `premultipliedLast` and
  `last`, under Half of both kinds: nil, m times the alpha, or m in place of the alpha. At alpha 0.6 the product gives
  0.30 and the replacement 0.50.
- U31. Other images: 8-bit gray, sRGB, 16-bit RGB and float RGB, each masked by samples 0, 128 and 255.
- U32. Other masks: image masks of 1, 2 and 4 bits, a gray mask of 16 bits, and both kinds with decode `[1, 0]`:
  as in U3 and U4, or not.
- U33. Which arguments give nil; when the result is not nil, also draw it. **(Each alone.)**
  - the image is an image mask, with an image mask and with a gray mask;
  - the image was already masked by `masking(_:)`: nil, the new mask alone, or both (m 128/255 and
    192/255: 0.38 for both); the image carries a masking color;
  - the mask is an RGB image, has alpha, or is in `genericGrayGamma2_2` (the inputs of U23 to U25);
  - the mask is itself masked, in either way.
- U34. Derived images: `copy()`, `copy(colorSpace:)` with sRGB, and `cropping(to:)` to the cells 1...2 by 0...1 of the
  result of U27. The mask is kept and cropped with the image, kept whole and squeezed into the
  crop, or lost.
- U35. Drawing state: global alpha 0.5 on U27; the modes `copy`, `sourceIn` and `destinationIn` with
  Half over the backdrop of U12. Here a mask is part of the source (A) according to D7; the table of U12 tells A from I. The cell with m = 0 under `copy`:
  transparent as for a source pixel of alpha 0 (`ImageDrawing/blend_copy`), or the backdrop.
- U36. Tiled drawing of the masked image: every copy is masked alike.
- U37. A masked image under `clip(to:mask:)` with the samples 64, 128, 192, 255: the product of both coverages.
- U38. Enlarging with quality `.none` and `.default`, when the image is one color and the mask is the row 0, 255 of U21: whether the
  quality reaches the mask.

### `copy(maskingColorComponents:)`

Image **K**: RGB, 8 bits, `noneSkipLast`, one row of cells, each 8 by 8 when drawn over the opaque backdrop.

- U39. D11: ranges `[100, 150, 50, 80, 0, 20]`. Cells: all components inside; each component at
  its minimum; each at its maximum; one component one below its minimum, for each; one
  above its maximum, for each; all outside. A cell shows the backdrop or its own color. This also tells "every" from "any".
- U40. Equal ends choose one color: `[200, 200, 100, 100, 50, 50]` with cells differing by 1 in one component.
- U41. Units (D12). The same image with the ranges as fractions (`[0.39, 0.59, ...]`): nothing is left
  out. Gray of 8 bits (two numbers), 1, 2 and 4 bits in sample units with every value, 16 bits with
  `[0x4000, 0x8000]`, 5 bits (`noneSkipFirst`, 16-bit pixels) with `[10, 20, 0, 31, 0, 31]`, and float
  samples with `[0.25, 0.5, 0, 1, 0, 1]`. For each: nil or an image, and the ends included or not.
- U42. Numbers that are not whole: `[100.5, 150.5, ...]` with cells 100, 101, 150 and 151. Truncated,
  rounded, or compared as they are.
- U43. Numbers outside the sample range: `[-10, 300, ...]` in all components, and a minimum above its maximum: nil,
  everything left out, nothing left out, or limited to the range. **(Each alone.)**
- U44. Images with alpha: `premultipliedLast`, `last` and `premultipliedFirst`: nil or an image. If there
  is one: pixels of one color at alpha 1 and 0.6, with ranges that hold only the color before
  premultiplication and then only the stored bytes, to tell which is compared. Position of the pairs for alpha first.
- U45. Skipped bytes: `noneSkipFirst` and BGRA order (`byteOrder32Little`) with ranges that are narrow in
  red only: the pairs follow the components and not the memory.
- U46. The decode array: gray with `[1, 0]` and the range `[0, 50]`, cells 0, 50, 205 and 255: stored
  samples are compared, or decoded values.
- U47. Which images give nil: an image mask; an image masked by `masking(_:)`; one that carries a masking color
  already (if not nil, whether the second replaces the first or joins it). **(Each alone.)**
- U48. An array with more numbers than needed (8 for RGB): nil, or the rest is ignored.
- U49. The result as a value: the properties and bytes of U28.
- U50. Drawing state: global alpha 0.5; `copy` and `sourceIn` at a left-out pixel: transparent, as for a source
  of alpha 0, or the backdrop. A fill under the image shows through [Qimg].
- U51. Derived images: `copy()`, `copy(colorSpace:)` with sRGB, and `cropping(to:)`: the masking color is kept or lost.
- U52. Reduced under `none` by 2, with one left-out pixel in each 2 by 2 cell, at each of the four places: the pixel
  that drawing picks (`ImageDrawing/reduce_2_2_false`) decides alone, or the cell is mixed.

The values of 1, 2 and 4 bits in U3, U32 and U41 are recorded for the whole sample domain in the tested layouts.

## Oracle answers

Each short probe name below denotes the public golden under
`conformance/goldens/CoreGraphics/ClipMasks/<name>.json`. Sample values in this
section are expressed in destination byte units (divide by 255). For white
fills, a single number denotes all four channels.

### Clipping: values and placement

- U1. `clip_gray_cells` gives 10, 30, ..., 230; `clip_image_cells` gives
  245, 225, ..., 25. The first memory row is at highest y. D1 and D2 hold for
  these undecoded 8-bit inputs.
- U2. Both cell probes give zero at all three exterior points. The 16-bit
  gray exception is recorded in U3.
- U3. `clip_gray_depth_1` gives [0, 255]; `clip_gray_depth_2` gives
  [0, 85, 119, 255]; `clip_gray_depth_4` gives 17 times each sample 0...15.
  `clip_image_depth_1` gives [255, 0]; `clip_image_depth_2` gives
  [255, 170, 136, 0]; `clip_image_depth_4` gives
  [255, 238, 238, 204, 187, 170, 153, 136, 119, 102, 85, 68, 51, 34, 17, 0].
  D2 and D3 therefore disagree with the simulator at the indicated middle
  samples. All six probes give zero outside. `clip_gray_depth_16` gives 255
  at every point including outside, consistent with the clip having had no
  effect. These are observed domains for these layouts.
  `clip_gray_depth_2_padded_orders`, `clip_gray_depth_4_padded_orders`,
  `clip_image_depth_2_padded_orders` and `clip_image_depth_4_padded_orders`
  repeat the complete domains in ascending, reversed and shuffled orders,
  with two extra padding bytes per row. All reproduce the same coverage
  per sample value as the original probes, including 119 and 136 for
  2-bit sample 2 and 238 for both 4-bit image-mask samples 1 and 2.
  The anomalous coverages follow the sample value across the tested positions
  and strides.
- U4. Both `clip_gray_decode` and `clip_image_decode` give
  [0, 64, 192, 255] for the reversed decode. Gray decode is ignored here,
  while image-mask decode reverses the usual inverse coverage.
- U5. The twenty-four `clip_gray_alpha_*` and `clip_image_alpha_*` recordings
  agree with N1 to byte rounding. For example on transparent, opaque source
  and global alpha 1 give (25,76,128,128) for gray and (25,76,127,127) for
  image mask; source and global alpha both 0.5 give alpha 32 for either kind.
  On the half-alpha backdrop, opaque fill with global alpha 1 gives
  (76,89,153,191) and (76,89,152,191), respectively.
- U6. `clip_scaled`, `clip_flip_x`, `clip_flip_y`,
  `clip_quarter_turn` and `clip_oblique` show that cells follow the CTM,
  including both reflections and both rotations.
- U7. `clip_then_translate` gives the original twelve values in the original
  bitmap positions. The clip stays fixed after translation.
- U8. `clip_rect_negative_width`, `clip_rect_negative_height` and
  `clip_rect_negative_both` all give the standardized rectangle and the
  original cell order.
- U9. `clip_rect_zero_width` and `clip_rect_zero_height` paint nothing,
  with empty but non-null bounds (8,8,0,24) and (8,8,32,0). `clip_rect_zero`
  paints nothing and returns null/empty bounds. `clip_rect_null` preserves
  prior clipping and bounds (8,8,48,48). `clip_rect_infinite` paints
  nothing but reports those same prior bounds, neither null nor empty.
- U10. `clip_offscreen` yields [110,130,150,30,50,70,0] at the sampled
  visible cells and exterior point. The visible samples retain their
  placement.
- U11. `clip_bounds_full` and `clip_bounds_zero_half` both report
  (8,8,32,24), even when half the mask is zero. `clip_bounds_prior`
  reports (16,16,24,16), the intersection. Degenerate cases are in U9.

### Clipping: state and drawing

- U12. The six `clip_blend_*` goldens agree with candidate I. At half
  coverage the RGBA bytes for clear, copy, sourceIn, sourceOut, destinationIn
  and destinationAtop are respectively (51,13,25,64), (76,89,153,191),
  (64,51,89,128), (64,51,89,128), (102,26,51,128), (115,64,115,192).
  Zero coverage and exterior points preserve the backdrop.
  `clip_draw_blend_copy` and `clip_draw_blend_sourceIn` give the same
  interpolation for drawn images within byte rounding.
- U13. `clip_clear_rect` leaves (102,25,51,127) at Half and the original
  opaque backdrop outside the clip.
- U14. `clip_multiple_gray_gray` and `clip_multiple_reverse` both give
  [3,15,38,70,23,55,98,150,43,95,158,230] in cell order.
  `clip_multiple_gray_image` gives [7,15,12,0,67,55,32,0,127,95,52,0].
  This confirms the product in N2 with byte rounding.
- U15. Both orders in `clip_path_ellipse_first` / `clip_path_ellipse_second`
  give [128,0,0,0]; the rectangle pair
  `clip_path_rectangle_first` / `clip_path_rectangle_second` gives
  [110,0,0,0]; the hole pair `clip_path_hole_first` /
  `clip_path_hole_second` gives [170,0,150,0]. N2 holds at these interior
  points, including zero coverage inside the hole.
- U16. `clip_state_restore` paints everywhere, `clip_state_nested_restore`
  restores the first mask's twelve values, and `clip_state_prior_path`
  preserves the earlier path clip.
- U17. `clip_state_reset` and `clip_state_reset_saved` paint everywhere;
  `clip_state_reset_restore` restores the original twelve cells.
- U18. `clip_current_path` reports pathEmpty true.
- U19. `clip_operation_stroke`, `clip_operation_gradient`,
  `clip_operation_image`, `clip_operation_image_mask` and
  `clip_operation_tile` all have alpha 128 at the interior point and zero
  outside. `clip_operation_repeated_fill` has alpha 191, consistent with
  two applications of N1.
- U20. `clip_layer_outside` gives alpha 128 at all three fill points,
  including their overlap; the mask covers the group once and still applies
  after the layer (alpha 128). `clip_layer_inside` gives [128,191,128]
  in the layer and alpha 255 at the later fill. The mask applies to each
  fill in the layer and ends with it.
- U21. `clip_interpolation_none_false` and `clip_interpolation_none_true`
  give [0,0,255,255,0]; `clip_interpolation_default_false` and
  `clip_interpolation_default_true` give [0,63,192,255,0]. The flag makes
  no difference in these cases. `clip_interpolation_changed` sets none
  when clipping and default before filling and gives the default sequence,
  showing the later quality can determine the result.
- U22. `clip_reduced` gives [240,240,0]. The sample selected in the
  repeating 2 by 2 cell is the last column of the second memory row.

### Clipping: restricted inputs

- U23. `clip_restricted_rgb` gives [0,255,130,220,70,128,0] for black,
  white, red, green, blue, mid-gray and exterior, respectively. All three
  color components can affect coverage. `clip_restricted_rgb_mixed` gives
  [248,228,145,62,110,30,123,143,0] for yellow, cyan, magenta,
  (128,0,0), (0,128,0), (0,0,128), (64,128,192), (192,128,64)
  and exterior. These observations constrain the RGB conversion, including
  its nonlinear combination of components.
- U24. `clip_restricted_gray_alpha` gives [200,200,200,0,0];
  `clip_restricted_rgb_alpha` gives 200 at every interior point and zero
  outside. The tested alpha values determine the coverage.
- U25. `clip_restricted_gamma` and `clip_restricted_linear` each give
  [64,64,128,128,192,192,0]. The recorded coverage follows the samples.
- U26. `clip_restricted_masked` gives 128 at all interior points;
  `clip_restricted_keyed` gives [0,0,0,0,255,255,0]. The inner masking
  alpha determines the observed coverage. U23–U26 demonstrate that D5's
  documented restrictions do not imply rejection by clipping.

### Masked images

- U27. `masking_gray_transparent` and `masking_image_transparent` retain
  the source cell placement with alpha [10,30,...,230] and
  [245,225,...,25], respectively. `masking_gray_backdrop` and
  `masking_image_backdrop` agree with the normal composite N1 within byte
  rounding. These confirm D7 and equal-size placement in N3.
- U28. `masking_metadata` returns dimensions [4,3,8,32,16], alphaInfo
  raw value 5, isMask false, same non-nil color space and unchanged provider
  bytes. `masking_original` draws the original with alpha 255.
- U29. `masking_size_single` and `masking_size_wide` paint only the top
  sampled third of the rectangle, with alpha [128,128,128,128] and
  [64,64,192,192] respectively; the other eight cells are zero.
  `masking_size_single_source` gives [10,30,50,70] at the top and zero in
  the other two rows. `masking_size_column` gives full rows of 32, 128, 224.
  `masking_size_larger` retains all 48 mask samples (10 through 245 in
  steps of 5) and repeats source colors in 2 by 2 blocks.
  `masking_size_two_by_two_mask` and `masking_size_two_by_two_source`
  sample a 4 by 6 grid in a 48 by 48 rectangle, with a 4 by 3 source
  and 2 by 2 mask and the reverse, respectively. Both cover the entire
  rectangle. The first memory row of the two-row image occupies the top
  third and its second row the remaining two thirds. In the mask case,
  alpha is [16,16,80,80] for the top two sampled rows and
  [160,160,240,240] for the other four. In the source case, alpha follows
  the three mask rows while source green is 30 in the top third and 120
  elsewhere (before premultiplication). D8 and N3 fail as general
  full-rectangle uniform scaling claims for unequal heights.
- U30. All four `masking_alpha_last_*` and
  `masking_alpha_premultipliedLast_*` return images. Alpha is
  [128,76,0,0] for gray and [127,76,0,0] for image masks: source alpha
  multiplies the mask.
- U31. `masking_source_gray`, `masking_source_srgb`,
  `masking_source_rgb16` and `masking_source_float` all return an image
  with alpha [0,128,255,0]; the RGB channels follow the respective drawn
  source colors at those coverages.
  For the float source (0.2,0.6,1) the recording at coverage 128 is
  (0.2,0.502,0.502) (`masking_source_float`): the colors are limited to the
  coverage, not multiplied by it.
- U32. `masking_mask_depth_1`, `masking_mask_depth_2` and
  `masking_mask_depth_4` give alpha 255 minus the uniformly scaled
  sample at every tested sample (unlike the clip anomalies of U3).
  `masking_mask_depth_16` gives [0,64,128,255,0].
  `masking_decode_gray` gives [255,191,63,0] at the first four cells;
  `masking_decode_image` gives [0,64,192,255]. Both reverse their
  usual polarity with decode [1,0]. The remaining sampled rows are zero.
- U33. All four `masking_restricted_source_*` return nil (image mask
  with either kind, previously masked and keyed source). The
  `masking_restricted_mask_rgb`, `masking_restricted_mask_rgb_alpha`,
  `masking_restricted_mask_gray_alpha`, `masking_restricted_mask_masked`
  and `masking_restricted_mask_keyed` return nil as well.
  `masking_restricted_mask_gamma` and `masking_restricted_mask_linear`
  return images with alpha [64,128,192,0], contrary to D9's device-space
  restriction. The other tested restrictions in D9 are confirmed.
- U34. `masking_derived_copy` and `masking_derived_space` draw the
  same cells and coverages as the original masked image.
  `masking_derived_crop` gives alpha [30,50,110,130,0]; the mask is
  cropped with the image.
- U35. `masking_global_alpha` halves the twelve alpha values.
  `masking_blend_copy`, `masking_blend_sourceIn` and
  `masking_blend_destinationIn` each give transparent at zero
  coverage; their intermediate alpha values are respectively 128,64,64.
  The mask acts as source alpha (candidate A), consistent with D7.
- U36. `masking_tiled` repeats the two sampled colors and alpha
  values 170 and 110 in two tiles, with a zero exterior sample.
- U37. `masking_under_clip` gives alpha
  [3,15,38,70,23,55,98,150,43,95,158,230,0,0,0], confirming the product.
- U38. `masking_interpolation_none` gives alpha [0,0,255,255,0]
  and `masking_interpolation_default` gives [0,63,192,255,0].
  Drawing quality reaches the mask.

### Color-keyed images

- U39. `key_ranges` omits the in-range cell and all six endpoints;
  each of the five representable one-component misses is drawn.
  `key_all_outside` draws the cell outside all three ranges and omits
  its in-range neighbor. This confirms D11 for those 8-bit components.
- U40. `key_equal` omits exactly the named color while drawing all six
  one-unit neighbors.
- U41. All probes in this group return images. `key_fractional_units`
  omits none of the source cells. `key_gray_depth_1`,
  `key_gray_depth_2`, `key_gray_depth_4`, `key_gray_depth_8` omit
  the selected inclusive sample ranges; the 4-bit case omits 5...10.
  `key_rgb555` omits the two red endpoints, and `key_float` omits
  red 0.25 and 0.5 while retaining 0.125 and 0.75. These confirm D12
  and inclusive ranges for those inputs. `key_gray_depth_16` contradicts
  D12 for its range [16384,32768]: all four source samples draw
  including both endpoints. `key_gray_depth_16_byte_units` with [64,128]
  omits stored 16384 and 32768, drawing 0, 1, 63, 64, 128 and 65535.
  `key_gray_depth_16_fraction_units` with [0.25,0.5] omits only stored 0.
  The 16-bit gray bounds act in 8-bit units for these cases, contrary to D12.
- U42. `key_noninteger` omits red 100, 101 and 150 and draws 151
  for [100.5,150.5]. This is consistent with truncation of the endpoints;
  it excludes a direct fractional comparison of the lower bound.
- U43. `key_out_of_range` returns an image and omits every sampled
  source cell; `key_reversed_range` returns an image and omits none.
  These observations do not distinguish clamping from comparison in
  wider numeric units for the out-of-range case.
  All six non-finite endpoint probes return an image. With red samples
  [0,64,128,192,255] and the other endpoint held at 128,
  `key_range_nan_maximum` and `key_range_positive_infinity_maximum`
  omit 128, 192 and 255; `key_range_negative_infinity_minimum` omits
  0, 64 and 128. `key_range_nan_minimum`,
  `key_range_positive_infinity_minimum` and
  `key_range_negative_infinity_maximum` omit none.
- U44. All six `key_alpha_last_*`, `key_alpha_premultipliedLast_*`
  and `key_alpha_premultipliedFirst_*` return nil; no component comparison
  with source alpha is observed.
- U45. `key_skip_first` omits the first cell and draws the second;
  `key_little_endian` draws the first and omits the second. The skip-first
  result follows logical red. `key_little_endian_first_red` and
  `key_little_endian_last_red` omit the pixel with blue 100;
  `key_little_endian_first_green` and `key_little_endian_last_green`
  omit green 100; `key_little_endian_first_blue` and
  `key_little_endian_last_blue` omit red 100. The pairs apply in blue,
  green, red order for both tested byteOrder32Little layouts, contrary to D10.
- U46. `key_decode` draws white and gray 205 for stored 0 and 50;
  stored 205 and 255 are omitted. The decoded values are compared.
- U47. `key_restricted_image_mask`, `key_restricted_masked`,
  `key_restricted_keyed` all return nil, confirming D13.
- U48. `key_extra_numbers` returns an image and duplicates the
  `key_ranges` drawing; trailing numbers are ignored in this case.
- U49. `key_metadata` returns [4,3,8,32,16], alphaInfo raw value 5,
  isMask false, same non-nil color space and original provider bytes.
- U50. `key_state_alpha` blends the retained colors at half alpha
  and leaves the omitted cells at backdrop color. `key_state_copy`
  and `key_state_sourceIn` make omitted cells transparent while
  preserving the backdrop outside the image.
- U51. `key_derived_copy` and `key_derived_space` give the original
  keyed drawing. `key_derived_crop` returns an image and leaves the
  backdrop visible in all four cropped cells, which are all in range.
- U52. `key_reduce_0`, `key_reduce_1`, `key_reduce_2` retain
  the color (200,100,50,255) at both interior sample points.
  `key_reduce_3` omits both. Under this reduction the last column of
  the second memory row determines the result.

### Documentation and derived expectations

D1–D3 are confirmed for the ordinary matching-depth cases of U1, U3 and
U32, with the clip depth and decode exceptions given in U3–U4. D4 is
confirmed for ordinary rectangles by U1, U2, U6–U11, U14–U15, with the
16-bit and degenerate cases described there. D5 is a documented restriction,
but U23–U26 show useful drawing even for the tested restricted inputs.
D6 is confirmed by U19. D7 is confirmed by U27, U30 and U35. D8 is
refuted by the one-row and uneven two-row sizing cases in U29. D9 is partially confirmed
and partially refuted by U33.

D10 is confirmed for the tested gray and RGB layouts by U39, U41,
U44–U45 and U48: pairs per color component, with the little-endian order
exception in U45. Additional numbers are accepted, and the tested
alpha-bearing images are rejected. D11 is confirmed by U39–U40 and U41
when the bounds use the observed sample units. D12 is confirmed for the
tested lower integer depths and float samples and refuted for 16-bit gray
(U41); U42–U43 qualify fractional and non-finite endpoints. D13 is
confirmed by U47.

N1 is confirmed within byte rounding by U5 and U27 for normal compositing.
N2 is confirmed at sampled interior points by U14–U15 and U37.
N3 is confirmed for matching-size images (U27) and for the larger
mask case (U29), but refuted as a general scaling rule by the one-row
and uneven two-row cases in U29.

## Not probed

Each point names inputs that would settle it.

- **Edges**: the outer edge of the mask's rectangle at fractional positions and under rotation, and the
  boundaries between mask cells. `MG` at x offsets of 1/8, recorded as whole rows.
- **The filters** that scale a mask when it is interpolated: the row 0, 255 enlarged by 16 under each
  quality, sampled along a row. The same for an image with a masking color, where left-out
  pixels may mix into their neighbors.
- **Exact bytes** of products of m, alpha and color: every pair of mask byte and source alpha. The
  tolerance of 2/255 does not need it.
- **An array that is too short** for `copy(maskingColorComponents:)`: the call may read memory past its
  end, so an answer would not be a fact about the API. An empty array is the same case.
- **When the mask is read**: a provider on memory that changes between the clip and the fill.
- **Shadows** of drawing under a mask, and of masked images: `setShadow` with blur 0 under Half, sampled where only the
  shadow falls, and with a mask that covers the object and not the shadow.
- **Other destinations**: gray, float and alpha-only contexts, PDF contexts, and the contexts UIKit makes, whose
  flipped CTM (U6) turns a mask over.
- **Non-finite rectangles** other than `.null` and `.infinite`: not what ordinary content has.
- CMYK and indexed images with a masking color: `[min, max]` for four components, and for one index.

- **Sizes that differ** (U29): the target composes on the finer count of each
  axis. A column is the one under the pixel's center; row `y` of `N` takes row
  `min(n - 1, floor((2 y n + N) / (2 N)))` of a side with `n` rows; and when
  exactly one side has a single row, only row 0 shows. This is not established.
  (Image, mask) heights (1,2), (2,1), (2,5), (5,2), (4,8), (8,4) and (1,8), every
  row of the finer grid sampled with distinct source colors and mask values per
  row, would settle the general rule.
- **16-bit gray keys** (U41): the target compares `ceil(sample / 257)`, which
  agrees with the three recordings. Samples 0, 1, 255, 256, 257, 258, 16449 and
  65535 with ranges `[0, 0]`, `[1, 1]`, `[63, 63]`, `[64, 64]` and `[255, 255]`
  would tell it from other reductions to 8 bits.
- **Negative fractional key bounds** (U42): the target truncates toward zero.
  8-bit gray samples 0 and 1 with `[-10, -0.5]` and `[-0.5, 0]` would settle it.
- **Decode on a 2- or 4-bit image mask** used as a clip: the target applies D3 and
  the decode to every sample, not the recorded middle values of U3. All samples
  under `[1, 0]` would settle it.
- **A non-finite rectangle** other than `.null` and `.infinite`: the target clips
  everything and keeps the bounds, as for `.infinite`.
- **Masked float sources** (U31): color is limited to the coverage instead of
  multiplied by it. A float source with color below 0.5 under a mask of 128 is
  such a sample (the recorded red 0.2 is unchanged); other float layouts are not observed.
  Colors below, at and above the coverage at mask 0, 64, 128 and 255, for `noneSkipLast`
  and `premultipliedLast`, would settle it.
- **Cropping a masked image** whose mask has another size (U34): a crop of a 4 by 3
  image with an 8 by 6 mask and with a 2 by 2 mask would settle it.

## Probe coverage

The public probes exercise U1–U52. The color-key range test includes both endpoints
of each component and single-component misses. A blue sample below zero in U39 is
outside the representable 8-bit domain. The separate out-of-range and all-outside
cases cover range rejection and the conjunction of the component tests. Reduction
probes sample interior destination pixels of a repeating source pattern, since a
whole-factor reduction maps multiple source cells into a single destination pixel.

The holdout repeats placement and polarity of gray and image masks, decode,
alpha and compositing, transforms, mask intersection and path clips, state
restoration and reset, clear and repeated fills, transparency layers, interpolation,
masked-image sizing, alpha, blending, cropping and clipping, and color-key ranges,
decode, component units, drawing alpha and blend modes with other inputs.
Follow-up holdout coverage also includes padded packed rows, mixed RGB
conversion, unequal mask heights, 16-bit gray key units and little-endian
component ordering.

For U17 the public probes record a fill after reset within a saved state and,
separately, a fill after restoring that state. U32's 4-bit domain and U35's
blend-mode cases use matching source and mask dimensions so each sampled
cell tests its intended coverage. The restricted gray-mask cases use
cell-center samples.

The three area-local compile goldens record successful compilation. The existing
inventory declarations and compile goldens also establish the public API signatures.
