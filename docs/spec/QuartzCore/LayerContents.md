<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/LayerContents

Spec memo for the image content of a `CALayer` and how `render(in:)` draws it (PROMPT.md §7.6 step 2,
a baseline area: nothing under `Sources/`). Documentation statements are own-words summaries of the
cited pages.

State of this memo (2026-12-21): the 169 public probes have oracle goldens. The observations below
specify render(in:) on those inputs; the placement model follows the sampled results. What the target
still gives differently is recorded in [known gaps](../../known-gaps/QuartzCore/LayerContents.md).

## Sources

Fetched 2026-12-19, one page at a time (for the reference pages, their DocC data). `Q` stands for
`https://developer.apple.com/documentation/quartzcore`, `L` for `Q/calayer`.

| Tag | Page |
|---|---|
| [contents] | L/contents |
| [gravity] | L/contentsgravity |
| [rect] | L/contentsrect |
| [center] | L/contentscenter |
| [scale] | L/contentsscale |
| [opaque] | L/isopaque |
| [render] | L/render(in:) |
| [flipped] | L/contentsareflipped() |
| [geo] | L/isgeometryflipped |
| [mag] [min] [bias] | L/magnificationfilter, L/minificationfilter, L/minificationfilterbias |
| [masks] | L/maskstobounds |
| [GT] | Q/calayercontentsgravity and its thirteen member pages |
| [GV] | Q/contents-gravity-values |
| [FT] | Q/calayercontentsfilter and its four member pages |
| [FV] | Q/scaling-filters |
| [draw] | https://developer.apple.com/documentation/coregraphics/cgcontext/draw(_:in:bytiling:) |
| [quality] | https://developer.apple.com/documentation/coregraphics/cgcontext/interpolationquality |
| [Gset] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreAnimation_guide/SettingUpLayerObjects/SettingUpLayerObjects.html |

## Scope

- Entries of this area in `api-docs/QuartzCore.json`: `CALayerContentsGravity` and
  `CALayerContentsFilter`, each whole: `init(rawValue:)`, `rawValue`, the constants (twelve and three)
  and five conformances. The filters are here because they decide what a scaled image looks like.
- The type pages list no `rawValue`; its entry cites the requirement of `RawRepresentable`, and its
  compile probe tells whether it is a `String`, as the initializer's parameter is.
- The `CALayer` members (`contents`, `contentsGravity`, `contentsRect`, `contentsCenter`,
  `contentsScale`, `isOpaque`, `contentsAreFlipped()`, the filters, `render(in:)`) have their entries and
  compile probes in `QuartzCore/CALayer`. Their behavior is specified here, and they are not entered
  twice.
- Used without being specified here: making a `CGImage` (`CoreGraphics/CGImage`), solid layers, opacity
  and nesting under `render(in:)` ([SolidColorViews](../UIKit/SolidColorViews.md)), the geometry and
  tree of layers ([CALayer](CALayer.md)).
- Elsewhere: drawing an image into a context directly (`CoreGraphics/ImageDrawing`), animation of these
  properties, transforms, masks, shadows, `contentsFormat`, dynamic range, pixels on an edge.

## Documented behavior

Content
- D1. `contents` is nil at first. A `CGImage` assigned to it is used in place of a backing store of the
  layer's own. [contents] The layer keeps the object it is given and makes no copy. [Gset]
- D2. For a layer that belongs to a view, contents should not be set directly: the view may replace
  them. [contents]
- D3. The background color is painted behind the image and shows through its transparent parts. The border
  is above the image and above the sublayers. [Gset]
- D4. A corner radius cuts the image only together with `masksToBounds`. [Gset] [masks]

Gravity
- D5. The default is `resize`. [gravity]
- D6. `resize` stretches to the whole bounds. `resizeAspect` keeps the proportions, fits inside
  and centers on the axis with room left. `resizeAspectFill` keeps the proportions, covers the bounds
  and centers on the axis that sticks out. [GT]
- D7. The other nine do not scale. `center` centers on both axes; `top`, `bottom`, `left` and `right` touch that
  edge and center on the other axis; the four corner values sit in that corner. [GT] [Gset]
- D8. With these nine, an image larger than the bounds may come out clipped, and one that is smaller leaves the
  background color visible around it. [Gset] No page says whether the clipping needs
  `masksToBounds` (U5).
- D9. The vertical names follow the direction of the vertical axis. Where `contentsAreFlipped()` is true,
  `top` puts the image at the bottom and `bottom` at the top. [gravity]
- D10. `contentsAreFlipped()` is false by default. [flipped] `isGeometryFlipped` is false by default and
  is said to leave the rendering of the layer's content as it is. [geo]

Part, scale and center
- D11. `contentsRect` picks the part of the image to use, in unit coordinates. Default (0, 0, 1, 1). Outside the
  unit rectangle the image's edge pixels are continued. An empty rectangle has no defined result. [rect]
- D12. `contentsScale` is the number of pixels per point, 1 by default for a layer the app makes. A
  view sets it on its own layer to suit the screen. [scale] For an assigned image it states the image's
  resolution. [Gset]
- D13. `contentsCenter` is the middle cell of a 3 by 3 division. With a gravity that resizes, the
  corner cells keep their size, the top and bottom middle cells stretch horizontally, the left and
  right middle cells vertically and the middle cell both ways. Default (0, 0, 1, 1), which stretches all.
  [center]
- D14. `contentsCenter` is applied after `contentsRect`. Outside the unit rectangle the result is undefined. A
  width or height that is 0 or very small counts as one source pixel centered at the place given.
  [center]

Filters
- D15. `magnificationFilter` and `minificationFilter` are `linear` by default. [mag] [min] `nearest`
  takes the nearest source pixel; `trilinear` is for minification, uses mipmaps, and some renderers may
  ignore it. [FT] `minificationFilterBias` is 0 by default and matters to `trilinear`. [bias]

Opacity flag
- D16. `isOpaque` is false by default. True lets the layer leave the alpha channel out of the backing store it makes
  for drawing, and obliges the app to fill the bounds with opaque content. An image assigned to `contents`
  keeps its alpha either way. [opaque]
- D17. A layer with a corner radius must not be marked opaque. [Gset]

Rendering
- D18. `render(in:)` draws the layer and its sublayers from the layer tree in the layer's own coordinates and
  without animations. [render] It does not mention any of the properties above.
- D19. `draw(_:in:byTiling:)` scales an image to fill a rectangle. [draw] How a context smooths a scaled
  image is guided by `interpolationQuality`. [quality]

## How the probes record

- Bitmaps as in `UIKit/SolidColorViews`: RGBA, 8 bits, device RGB, `premultipliedLast`, with the axis turned so
  that y runs down, colors as premultiplied components through `r.samples`. Because of D2 the layer under test is
  a sublayer of a plain host view's layer. The host is colorless unless stated, so that nothing drawn reads
  as four zeros.
- Points are named by their pixel `(x, y)` in the host, y down, and asked for at `(x + 0.5, y + 0.5)`.
- Flat-cell samples generally keep at least 3 points and 2 source pixels from candidate edges,
  including cell edges. U22 samples a ramp; U21 also records complete center traces through
  every destination pixel, including seams, to resolve subpixel stretch intervals.
- Layers are 1 pixel per point in the bitmap. `contentsScale` is set explicitly wherever it matters.
- Images are made from bytes the probe states, row 0 first, device RGB, 8 bits, `premultipliedLast`,
  `shouldInterpolate` true. "Row 0" is the first row in memory. Every cell is one flat color.

| Image | Pixels | Cells |
|---|---|---|
| A | 32×16 | four columns, two rows, 8×8 each |
| B | 64×32 | as A, 16×16 each |
| N | 32×32 | columns 8, 16, 8 and rows 8, 16, 8 |
| M | 64×64 | columns 16, 32, 16 and rows 16, 32, 16 |
| T | 32×16 | as A; row 0 alpha 0, 0.2, 0.6, 1 with one hue, row 1 opaque |
| P | 2×1 | black, white, both opaque |

Cell colors of A and B, row 0: red, green, blue, yellow; row 1: cyan, magenta, (0.4, 0.4, 0.4),
(1, 0.4, 0). N and M use red, green, blue in row 0, yellow, (0, 0.4, 0.2), cyan in row 1, and
magenta, (0.4, 0.4, 0.4), (1, 0.4, 0) in row 2.
All are different, so a sample names its cell.

| Layout | Host | Frame of the layer |
|---|---|---|
| Large | 176×112 | (40, 16, 96, 80) |
| Small | 176×112 | (72, 48, 32, 16) |

## Working model from the public observations

Let the image be `W × H` pixels, `r` the `contentsRect`, `s` the positive `contentsScale`, `(bw, bh)` the size
of the bounds. The part used is `r.width * W` by `r.height * H` pixels; its natural size in points is
`(w, h) = (r.width * W / s, r.height * H / s)`. The rectangle it fills, relative to the bounds' origin:

- `resize`: (0, 0, bw, bh).
- `resizeAspect`, `resizeAspectFill`: `k` is the smaller or the larger of `bw / w` and `bh / h`; size
  `(k w, k h)`, centered.
- others: size `(w, h)`; x is 0, `(bw - w) / 2` or `bw - w`; y is 0, `(bh - h) / 2` or `bh - h`.

For image A in layout Large, with `s = 1` and the whole image:

| Gravity | Rectangle in the layer | Cell |
|---|---|---|
| `resize` | (0, 0, 96, 80) | 24×40 |
| `resizeAspect` | (0, 16, 96, 48) | 24×24 |
| `resizeAspectFill` | (-32, 0, 160, 80) | 40×40 |
| `center` | (32, 32, 32, 16) | 8×8 |
| `left`, `right` | (0, 32, 32, 16), (64, 32, 32, 16) | 8×8 |
| `bottom`, `top` | (32, 0, 32, 16), (32, 64, 32, 16) | 8×8 |
| corner values | x 0 for left, 64 for right; y 0 for bottom, 64 for top | 8×8 |

In the default downward context, row 0 is at the upper edge of the image. The vertical
placement is reversed from the ordinary downward-coordinate reading of the names.
Unknown gravity is normalized to center. Overflow is visible until masksToBounds clips it.
Use the standardized source rectangle for the tested negative width; a zero extent draws
nothing. Map the requested rectangle including any out-of-image portion, leaving that portion
undrawn. Positive scale divides the natural size; zero scale draws nothing in the center
case, and -1 behaves as 1 there. For resizes without nine-part content, positive scale cancels
out of the destination geometry. Nine-part content uses the fitted/filled destination rectangle
and preserves the outer cells' natural point sizes where there is room. For the tested
out-of-unit centers (0.5, 0.5, 1, 1) and (-0.5, -0.5, 1, 1), the traces confirm
the rule without clamping the center to the source. The 16 source pixels outside the
center on each axis keep their natural sizes and the full requested center, including
its out-of-image portion, stretches over the remaining destination. Only the portion
mapped from inside the image is drawn. In the 96×80 layer, the trailing case draws
through pixel x=55 and y=47; the leading case starts drawing at x=40 and y=32 (U21).
Each zero center extent
acts as a one-source-pixel interval centered at the supplied coordinate. The tested positive
extent of 0.005 in a 32-pixel image retains its fractional width from the supplied origin,
including at a pixel boundary, contrary to the very-small-extent rule in D14. Context interpolation
quality controls sampling in render(in:). See U4–U23 for the evidence and limits of this model.

## Oracle answers to U1–U34

Each cited basename identifies a public golden in
`conformance/goldens/QuartzCore/LayerContents/`; the matching probe supplies its inputs
and sample coordinates. The observations apply to the tested renderer and inputs.

### Values held

- U1. The whole raw strings, in constant order, are `"resize"`, `"resizeAspect"`,
  `"resizeAspectFill"`, `"center"`, `"left"`, `"right"`, `"top"`, `"bottom"`,
  `"topLeft"`, `"topRight"`, `"bottomLeft"`, `"bottomRight"` for gravity and
  `"linear"`, `"nearest"`, `"trilinear"` for filter
  (`CALayerContentsGravity_raw_values`, `CALayerContentsFilter_raw_values`).
  All constants round trip equal and distinct (the two `*_roundtrip` goldens).
  Both raw-value types keep "" and "custom-value" (the two `*_unknown` goldens).
- U2. `layer_defaults` records nil contents, resize gravity, unit rect and center,
  scale 1, opaque false, contentsAreFlipped true, isGeometryFlipped false, both
  filters linear and bias 0. The flipped result contradicts D10. `view_defaults`
  records the same values except opaque is true for both view and layer.
- U3. `contents_identity` records object identity, unchanged scale 2, bounds
  size 90×70 and opaque true, then nil on clearing. A String and UIImage are
  retained (`contents_storage_string`, `contents_storage_uiimage`).
  Assigning custom-value gravity reads back center (`contentsGravity_storage_unknown`).
  Rect and center preserve the supplied components, including negative width,
  outside coordinates and all zeros (`contentsRect_storage`, `contentsCenter_storage`).
  Scale preserves 2, 0.5, 0 and -1 (`contentsScale_storage_two`, `contentsScale_storage_half`,
  `contentsScale_storage_zero`, `contentsScale_storage_negative`).
  `isOpaque_storage` records both assigned Boolean values unchanged.

### Placement

- U4. The twelve `gravity_resize`, `gravity_resizeAspect`, `gravity_resizeAspectFill`,
  `gravity_center`, `gravity_left`, `gravity_right`, `gravity_top`, `gravity_bottom`,
  `gravity_topLeft`, `gravity_topRight`, `gravity_bottomLeft`, and `gravity_bottomRight`
  goldens agree with the rectangles above: all eight cells have their expected color,
  with red at the upper left of the image. Top and its corners put the image at y=64
  of the layer; bottom and its corners put it at y=0, consistent with D9 and the
  observed default flip. Fixed-gravity samples outside the image are clear.
- U5. Contents can extend beyond the layer: `overflow_center_false`,
  `overflow_topLeft_false`, `overflow_bottomRight_false`, and `aspect_overflow_false`
  record colored samples outside the bounds. Their respective true variants record
  clear outside samples and preserve the inside colors.
- U6. In the untouched context row 1 appears first in the bitmap and topLeft
  occupies the upper sampled edge; in the turned context row 0 appears first and
  topLeft occupies the lower edge (`axis_resize_false`, `axis_resize_true`,
  `axis_topLeft_false`, `axis_topLeft_true`).
- U7. Flipping geometry on the child alone yields contentsAreFlipped values
  [true,false] for host and child, unchanged row orientation for resize and topLeft
  at the upper edge. Flipping the host alone yields [false,false], reversed row
  orientation and topLeft at the lower edge. Flipping both yields [false,true],
  reversed row orientation and topLeft at the upper edge. The six
  `geometry_false_true_resize`, `geometry_false_true_topLeft`,
  `geometry_true_false_resize`, `geometry_true_false_topLeft`,
  `geometry_true_true_resize`, `geometry_true_true_topLeft` goldens show these
  effects, contrary to the content-rendering assertion in D10.
- U8. `gravity_unknown` has clear samples outside the centered 32×16 rectangle
  and green and gray inside it, consistent with center. Its storage also reads center (U3).
- U9. `offset_bounds` shows the normal full image placement in the host despite
  the nonzero bounds origin.

### Part of the image

- U10. `crop_top_half` shows row 0 alone stretched across the destination.
- U11. `crop_middle_columns` shows columns 1 and 2 filling the width; with center
  the samples fit a 16×16 rectangle (`crop_middle_columns_center`). Aspect fitting
  uses the cropped square, 80×80, with clear samples at either side
  (`crop_middle_columns_aspect`).
- U12. Outside the image, nothing is drawn: `crop_outside_horizontal` shows clear
  outer thirds and red/yellow and cyan/orange inside the middle third;
  `crop_outside_vertical` shows clear outer thirds vertically and both rows inside.
  `crop_outside_translucent` keeps the transparent first cell transparent and
  has clear outside samples too. This contradicts D11's edge continuation.
- U13. All samples are clear in `crop_zero_width`, `crop_zero_height`, and
  `crop_zero_both`.
- U14. `crop_negative_width` displays the normal full image with no horizontal
  mirroring, consistent with standardizing (1,0,-1,1) while keeping the stored components.

### Scale

- U15. `scale_center_two` and `scale_topLeft_two` match the 32×16 point size of
  image B at scale 2; `scale_center_half` and `scale_topLeft_half` match the
  64×32 point size of A at scale 0.5.
- U16. `scale_resize_two`, `scale_resizeAspect_two` and `scale_resizeAspectFill_two`
  agree with the unscaled geometry for their respective gravities, including clear
  aspect-fit margins and clipped-by-the-sample-region aspect-fill colors.
- U17. `scale_center_zero` is entirely clear; `scale_center_negative` matches
  the natural size at scale 1 for -1.

### Nine parts

- U18. `nine_parts_resize` shows fixed 8×8 point corners and a stretched middle,
  including middle-cell samples at (12,12) relative to bounds.
- U19. `nine_parts_scale` records the same sample colors as U18 with the doubled
  image and scale 2; the corners remain 8×8 points.
- U20. The nine `nine_parts_center`, `nine_parts_left`, `nine_parts_right`,
  `nine_parts_top`, `nine_parts_bottom`, `nine_parts_topLeft`,
  `nine_parts_topRight`, `nine_parts_bottomLeft` and `nine_parts_bottomRight`
  show the natural-sized square at the gravity's position.
  `nine_parts_resizeAspect` shows fixed corner widths in the centered 80×80
  fitted square with clear horizontal margins. `nine_parts_resizeAspectFill`
  shows only the middle row of the nine-cell grid across the sampled height,
  with yellow at the left, the middle green throughout the interior and cyan at
  the right (the upper and lower corner rows lie outside the sampled region).
- U21. `nine_parts_point` matches `nine_parts_resize` at the recorded points:
  the center color stretches across the middle. The individual-pixel probes below
  distinguish the precise interval and the effect of interpolation.
  `nine_parts_horizontal` and `nine_parts_vertical` show three-part scaling
  along only the designated axis. `nine_parts_crop` shows only the four upper-left
  source cells with red in the first corner and the middle color across most of
  the destination, consistent with applying the center to the cropped image.
  `nine_parts_small` shows only the four corner colors, with the split at the
  destination midpoint on each axis, consistent with compressing the vertical
  corners and retaining the horizontal corners.

  `nine_parts_outside` tests center (0.5, 0.5, 1, 1) on a 32×32 image in
  a 96×80 layer. In layer coordinates, the column at x=48.5 reads blue,
  cyan, cyan and orange at y=4.5, 12.5, 20.5 and 40.5, respectively. The row
  at y=40.5 reads magenta, gray, gray and orange at x=4.5, 12.5, 20.5 and
  48.5. All samples at x=76.5 or greater or y=60.5 or greater are clear.
  These observations fit applying the nine-part division without clamping the
  requested center to the source: the first 16 pixels keep their natural size,
  then the requested source interval [16,48) stretches to destination [16,96)
  horizontally (2.5×) and [16,80) vertically (2×). The in-image portion
  [16,32) therefore reaches x=56 and y=48, with the portion mapped from outside
  the image left undrawn. The samples establish stretching beyond the original
  image's size and a clear region before the far edges.

  `nine_parts_outside_trailing_traces` and `nine_parts_outside_leading_traces`
  confirm the model with complete pixel traces at interpolation `.none`.
  Both use a coordinate-encoded 32×32 source at scale 1 in a 96×80 destination
  (RGB bytes (73x mod 256, 101y mod 256, 64), alpha 255). Destination pixel
  ranges below are zero-based and inclusive.

  - Trailing center (0.5, 0.5, 1, 1): destination x=0–15 and y=0–15 map
    one-to-one to source columns and rows 0–15. At x=16–55, source columns
    16–31 appear in alternating runs of three and two pixels, beginning with
    three. At y=16–47, source rows 16–31 appear twice each. Destination
    x=56–95 and y=48–79 are clear along the respective traces. The outer-cell
    traces at y=8 and x=8 have identical boundaries and source-axis mappings
    to the center traces at y=40 and x=48.
  - Leading center (-0.5, -0.5, 1, 1): the requested source interval [-16,16)
    maps to [0,80) horizontally and [0,64) vertically, with source pixels
    16–31 retaining their natural size after it. Destination x=0–39 and
    y=0–31 are clear. At x=40–79, source columns 0–15 appear in alternating
    runs of three and two pixels, beginning with three; at y=32–63, source
    rows 0–15 appear twice each. Destination x=80–95 and y=64–79 map to
    source pixels 16–31 one-to-one. The outer-cell traces at y=72 and x=88
    have identical boundaries and source-axis mappings to the center traces.

  D14 leaves out-of-unit centers undefined; these observations confirm the
  unclamped-center rule for the two tested rectangles.

  The twelve `nine_parts_pixel_*` goldens record the complete horizontal and vertical
  center traces of a 96×80 destination with a 32×32 source at scale 1. Source pixel
  (x,y) has RGB bytes (73x mod 256, 101y mod 256, 64), with alpha 255. Thus columns
  15 and 16 have red bytes 71 and 144, and rows 15 and 16 have green bytes 235 and 80.
  The following intervals refer to zero-based destination pixels, inclusive.

  With interpolation `.none`:

  - `nine_parts_pixel_zero_boundary_none` sets center (0.5,0.5,0,0). Horizontal
    pixels 15–47 are column 15 and 48–80 are column 16; vertical pixels 15–39
    are row 15 and 40–64 are row 16. The outer pixels retain their natural
    sizes. The result is consistent with stretching one source pixel centered
    on the boundary, half from each adjoining pixel.
  - `nine_parts_pixel_zero_width_none` and `nine_parts_pixel_zero_height_none`
    produce the same boundary split on the zero-extent axis, while the other
    axis expands its 16-pixel center normally (four destination pixels per
    source row or five per source column, respectively).
  - `nine_parts_pixel_zero_pixel_center_none` sets both zero extents at 0.515625,
    the center of source pixel 16. Horizontal pixels 16–80 and vertical pixels
    16–64 are pixel 16 alone, consistent with the one-pixel centered interval.
  - `nine_parts_pixel_tiny_boundary_none` sets (0.5,0.5,0.005,0.005), and
    `nine_parts_pixel_tiny_pixel_center_none` sets (0.513125,0.513125,0.005,0.005).
    Both give the same nearest traces as the zero extent at pixel center, with
    pixel 16 alone stretched. At the boundary this differs from a zero extent:
    the positive extent selects the fractional interval starting at the supplied
    origin, rather than widening it to a centered whole source pixel as D14
    describes for very small extents.

  With `.default` interpolation, the same geometry produces mixed samples.
  The following examples give component bytes, using the red channel for the
  horizontal trace and green for the vertical trace:

  - `nine_parts_pixel_zero_boundary_default` has a staircase between columns 15
    and 16: horizontal pixels 20–27 are 76, 28–35 are 81, 36–43 are 90,
    44–47 are 108, 48–51 are 107, 52–59 are 125, 60–67 are 134, and 68–75
    are 139. Vertically it descends from 235 through 226, 216, 197, 158,
    157, 118, 99 and 89 to 80. The small reversal at the horizontal midpoint
    is present in the golden.
  - `nine_parts_pixel_zero_width_default` reproduces that horizontal staircase,
    and `nine_parts_pixel_zero_height_default` reproduces the vertical staircase.
    On the nonzero axis, both show varying interpolated colors across the expanded
    16-pixel center, rather than runs of four or five identical source pixels.
  - `nine_parts_pixel_zero_pixel_center_default` blends around pixel 16 even
    though the `.none` trace selects that pixel alone. Horizontal pixels 16–19
    have red 107, 44–52 have 144, and 77–80 have 180. Vertically pixels 16–18
    have green 157, 37–43 have 80, and 62–64 have 130.
  - `nine_parts_pixel_tiny_boundary_default` has two broad plateaus: red 107 at
    x=16–40 and 125 at x=41–79; green 157 at y=16–34 and 118 at y=35–64.
    These blends straddle the boundary color and differ from the zero-extent
    staircase. `nine_parts_pixel_tiny_pixel_center_default` is nearly constant
    at pixel 16, with red 139 at x=16–22, 144 at x=23–73 and 148 at x=74–79,
    and green 89 at y=17–21, 80 at y=22–58 and 86 at y=59–64.

### Sampling

- U22. All three `magnification_nearest`, `magnification_linear` and
  `magnification_trilinear` goldens have the same smoothed staircase, with
  intermediate gray values, rather than the nearest step. Both
  `interpolation_nearest_none` and `interpolation_linear_none` show 32 black
  then 32 white pixels; both `interpolation_nearest_high` and
  `interpolation_linear_high` match the default smoothed staircase. The
  context's interpolationQuality wins over the layer's magnificationFilter.
- U23. `minification_nearest`, `minification_linear` and `minification_trilinear`
  all show the same opaque grays (128/255, 127/255, 127/255). In these cases
  render(in:) ignores both layer filters; D15 describes filtering in general.

### Composition

- U24. `alpha_none_false`, `alpha_solid_false`, and `alpha_half_false` show
  source-over composition, including uncovered background. For the half-alpha
  background the sample with image alpha 0.2 is (0.207843,0.078431,0.4,0.6);
  the uncovered background is (0.007843,0.098039,0.501961,0.501961).
- U25. `group_opacity` shows opacity 0.5 applied to the layer as a group over
  white, e.g. red becomes (1,0.498039,0.498039,1).
- U26. `composition_order` confirms background below image, child above image,
  and white border above both: the uncovered child is green, the partially
  transparent image over blue gives (0.607843,0.078431,0.4,1), the opaque
  image is cyan, and the two border samples are white.
- U27. `rounded_false` has red at the corner; `rounded_true` has clear there
  with the interior preserved. With no image, `rounded_background` has a
  clear corner and the background color elsewhere.
- U28. `image_format_srgb` and `image_format_skip` show
  (96,144,192,255)/255, `image_format_gray` shows (96,96,96,255)/255,
  and `image_format_straight` shows (48,72,96,128)/255. The straight alpha
  image is premultiplied and the skipped alpha byte is ignored.
- U29. `nonimage_string` and `nonimage_uiimage` show only the background.
  `image_mask` shows (192,203,255,255)/255 at both points for a mask with
  bytes 64 over opaque blue. The foreground is white: `image_mask_clear_red`
  and `image_mask_clear_green` both record premultiplied RGBA
  (0.74902,0.74902,0.74902,0.74902) at both samples. Over opaque black,
  `image_mask_black_red` and `image_mask_black_green` both record
  (0.74902,0.74902,0.74902,1). This agrees with coverage (255−64)/255
  and establishes that the tested context fill colors have no effect.
- U30. `nonimage_nil` shows only the half-transparent background after clearing
  the image.

### Opaque flag

- U31. `alpha_none_true`, `alpha_solid_true`, `alpha_half_true` exactly
  match their false counterparts. Assigned images retain alpha as in D16.
- U32. `empty_opaque_false_clear` and `empty_opaque_true_clear` are clear;
  `empty_opaque_false_half` and `empty_opaque_true_half` both show
  the same half-alpha background.
- U33. `draw_backing_false_false` and `draw_backing_true_false` record clear
  pixels, nil contents and zero draw calls before and after render(in:).
  With display() first, `draw_backing_false_true` and `draw_backing_true_true`
  record non-nil contents, one draw call before render and still one after.
  The left half is the drawn orange; the undrawn right half is clear when
  opaque is false and opaque black when true.
- U34. `draw_assigned_image` records the assigned image's red and magenta
  samples and zero calls to draw(in:).

## Not probed

`QuartzCore/LayerContentsOnTarget` adds and changes no probe, so what follows stays unobserved; each
entry says what a later probe would record. Where the target traps with `nashiUnimplemented`, a public
probe added now would fail there.

- `contentsRect`, `contentsCenter` and `contentsScale` with NaN or infinity: setting each, reading it back and
  drawing image A with `resize` and `center` would settle them.
- What the screen shows as opposed to `render(in:)`. Only a screenshot of a window would tell.
- `minificationFilterBias` other than 0 with `trilinear`: the image of U23 with biases -1 and 1.
- These properties under a transform, and layers with a mask or filters: the layouts above with a
  rotation of 90 degrees, and with each such property set.

- The context `draw(in:)` receives from `display()`: the target gives it layer coordinates with y
  running toward the last row of the image. A layer that fills one corner and records the pixels of
  `contents` (as a `CGImage`, row 0 first) with their size would settle it, at whole, fractional and empty
  bounds.
- `display()` on a plain `CALayer`, on a subclass that does not override `draw(in:)`, on empty bounds
  and on bounds of a fraction of a pixel (the target traps on the plain layer, on a subclass that reaches the
  base `draw(in:)` and draws nothing, but gives empty bounds no contents and draws a fraction of a
  pixel as a whole one); reading `contents` afterwards would settle each. For the two
  layers without drawing of their own, do it with `isOpaque` both ways and record `render(in:)` too.
- Neighbors sampled at the edge of a `contentsRect` (the target reads the whole image): a crop of a
  two-color ramp, cropped in its middle and magnified, with every pixel recorded.
- Unequal fixed parts of a center rectangle that do not fit (the target traps; equal ones it shrinks to meet at the midpoint):
  a 64×64 image with center (0.125, 0.125, 0.25, 0.25) in a 24×16 layer, with full center traces.
- Reduction at interpolation `.none`, and scaling at `.low` and `.medium` (the target traps on all): the images of U22 and U23, magnified and reduced, under each quality, with full traces.
- `display()` of a layer that is flipped or lies below flipped geometry (the target traps): a layer
  filling one corner, with the pixels of `contents` recorded.
- Flipped geometry under `render(in:)` of a sublayer alone (the target traps when a layer above the
  receiver is flipped).
- `convert(_:to:)` and `convert(_:from:)` across a superlayer whose `isGeometryFlipped` is true: the
  converted points, both directions.
- A border together with a corner radius: corner samples of `render(in:)` with `borderWidth` and
  `cornerRadius` both above zero.
- `isOpaque` of a custom `UIView` subclass without an override of `draw(_:)`. With an override, and on a
  plain `UIView`, `init(frame:)` leaves both the view and its layer opaque (`UIKit/DrawRect` goldens
  `defaults_subclass` and `defaults_plain`; [DrawRect](../UIKit/DrawRect.md), Q1).

## Probe coverage

The public set records the raw constants and setter values, placement and clipping,
coordinate direction, cropped and nine-part contents, resolution and filters,
composition, image formats and opacity, including layers that draw their own content.
The holdout set samples value storage and image identity, placement, cropping,
resolution, nine-part scaling, filters, opacity and background composition,
overflow and rounded clipping, bounds origins, image formats and backing-store
drawing with variations in inputs, geometry, sample points or colors.
