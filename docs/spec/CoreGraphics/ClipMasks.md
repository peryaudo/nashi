<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/ClipMasks

Spec memo for masking with images: clipping a bitmap `CGContext` with `clip(to:mask:)`, and drawing the
images that `CGImage.masking(_:)` and `CGImage.copy(maskingColorComponents:)` return (PROMPT.md §7.6
step 2, a baseline area: nothing under `Sources/`). Documentation statements are own-words summaries
of the cited pages.

State of this memo (2026-12-19): Public and holdout probe sources are prepared. No oracle answer for the questions
below exists yet; goldens of other areas are cited where they bear on them.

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

Derived here, not stated by a page; the probes are to confirm or refute them.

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

## Unspecified: confirm with a probe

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

No question here has a domain without a rule: the values of 1, 2 and 4 bits in U3, U32 and U41 are few and recorded whole.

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

For U17 the public probes record a fill after reset within a saved state and,
separately, a fill after restoring that state. U32's 4-bit domain and U35's
blend-mode cases use matching source and mask dimensions so each sampled
cell tests its intended coverage. The restricted gray-mask cases use
cell-center samples.

The revised probe recordings await the oracle. The existing inventory declarations
and their compile goldens remain the source of the public API signatures.
