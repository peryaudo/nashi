<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/LayerContents

Spec memo for the image content of a `CALayer` and how `render(in:)` draws it (PROMPT.md §7.6 step 2,
a baseline area: nothing under `Sources/`). Documentation statements are own-words summaries of the
cited pages.

State of this memo (2026-12-19): written before any probe of the area ran. It holds no oracle answer.
Every placement given under "Working model" is a hypothesis for choosing inputs.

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
- Samples keep at least 3 points and 2 source pixels from every edge that any candidate answer
  puts there, cell edges of the image included. U22 is the one measure that samples a ramp.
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
(1, 0.4, 0). N and M use these eight around the middle in reading order and (0, 0.4, 0.2) in the middle.
All are different, so a sample names its cell.

| Layout | Host | Frame of the layer |
|---|---|---|
| Large | 176×112 | (40, 16, 96, 80) |
| Small | 176×112 | (72, 48, 32, 16) |

## Working model (hypothesis)

Let the image be `W × H` pixels, `r` the `contentsRect`, `s` the `contentsScale`, `(bw, bh)` the size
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
| one vertical edge value | (32, 0, 32, 16) or (32, 64, 32, 16) | 8×8 |
| corner values | x 0 or 64, y 0 or 64 | 8×8 |

## Unspecified: confirm with a probe

Values held
- U1. The raw strings of the twelve gravities and three filters. No rule generates them, so all fifteen must
  be recorded whole. Also whether `init(rawValue:)` with such a string equals the constant, and keeps an
  unknown or an empty string.
- U2. The values read from a new `CALayer`: all the defaults of D1, D5, D10 to D16. The same for the layer of a
  `UIView` in no window, where the pages let `contentsScale` and `contentsGravity` differ, and for that view's
  `isOpaque` against its layer's.
- U3. What each setter keeps. `contents`: the same `CGImage` object, or an equal one; nil after it; a value that
  is no image (a `String`, a `UIImage`). `contentsGravity`: an unknown raw value. `contentsRect` and
  `contentsCenter`: outside the unit rectangle, negative size (as given, or standardized), empty.
  `contentsScale`: 2, 0.5, 0, -1. Whether setting `contents` changes `contentsScale`, `bounds` or `isOpaque`.

Placement, image A in layout Large unless stated
- U4. The rectangle of each of the twelve gravities. Sample the center of all eight cells, which also fixes
  orientation, and for the nine fixed ones a point of the layer outside the rectangle. Separately: do `top` and the two
  `top` corners mean y = 0 or y = 64 of the layer in iOS's downward coordinates? D9 allows both.
- U5. Is an image that sticks out cut at the bounds without `masksToBounds`? Image B in layout Small, gravities
  `center`, `topLeft`, `bottomRight`, with `masksToBounds` false and true: with `center` the image
  would fill (56, 40, 64, 32) of the host, so (64, 48) and (80, 44) are outside the layer and
  inside the image. And `resizeAspectFill` in Large, where host (20, 36) is outside the layer. Either the cell's
  color or zeros.
- U6. Which way up is the image when the context's axis is not turned? Render the layer itself (bounds
  (0, 0, 96, 80), `resize`) into an untouched context of 96×80, then into one turned as above: row 0 at the top in both, at the
  bottom in the first, or otherwise. Repeat with gravity `topLeft`.
- U7. `isGeometryFlipped` true on the layer, on its superlayer, and on both: `contentsAreFlipped()` each time,
  and the place and orientation of image A with `topLeft` and with `resize`.
- U8. An unknown gravity when drawn: like `resize`, like `center`, or nothing.
- U9. Bounds with origin (10, 6): does the image move with the bounds, so that the host shows what it does with
  origin (0, 0)?

Part of the image
- U10. Does y of `contentsRect` count from row 0? Rectangle (0, 0, 1, 0.5) with `resize`: row 0 alone or row 1
  alone over the layer.
- U11. Rectangle (0.25, 0, 0.5, 1): with `resize`, columns 1 and 2, each 48 wide. With `center`, is the
  natural size that of the part (16×16 at (40, 32)) or of the whole image (32×16 at (32, 32))? With `resizeAspect`, are the
  proportions those of the part (80×80 at (8, 0)) or of the image (96×48 at (0, 16))?
- U12. Rectangle (-1, 0, 3, 1) with `resize`. In the layer, at y 20: x 12 is red if the edge is continued
  or the rectangle is cut to the unit one, green if the image repeats, zeros if nothing is there; x 36 is red if
  continued, green if cut; x 60 yellow if continued, blue if cut. The same vertically with (0, -1, 1, 3), and
  with image T, whose first column is transparent in row 0 and opaque in row 1.
- U13. An empty `contentsRect` when drawn: zero width, zero height, both. Nothing, one line of pixels
  stretched, or the whole image.
- U14. A negative width, (1, 0, -1, 1): mirrored, the same as the standardized rectangle, or nothing.

Scale
- U15. Image B with `contentsScale` 2 and image A with 0.5, at `center` and `topLeft`: natural size
  divided by the scale (32×16 and 64×32) or unchanged.
- U16. `contentsScale` 1 and 2 with the three resizing gravities: the same samples or not.
- U17. `contentsScale` 0 and -1 with `center`: as 1, nothing, or something else.

Nine parts, image N in layout Large
- U18. `contentsCenter` (0.25, 0.25, 0.5, 0.5), `resize`, scale 1: are the corners 8×8 points, the middle (8, 8, 80, 64)?
  In the layer, (14, 14) is the middle cell if so and the corner cell when all is stretched. Sample all nine cells.
- U19. Image M with the same center and scale 2: corners 8×8 points (divided by the scale) or 16×16. (12, 12) is the
  middle cell or the corner cell.
- U20. The same center with each other gravity. For the fixed ones: no effect? For the two that keep the proportions: is the
  grid laid into the fitted rectangle (80×80), with fixed corners or with scaled ones, or into the whole bounds?
- U21. Further cases, each with `resize`:
  - Center (0.5, 0.5, 0, 0): with D14 the corners are nearly 16×16, so (12, 12) is the middle cell; ignored, it
    is the corner cell.
  - Center (0.25, 0, 0.5, 1) and (0, 0.25, 1, 0.5): three parts along one axis.
  - Combined with `contentsRect` (0, 0, 0.5, 0.5) and center (0.5, 0.5, 0.5, 0.5): relative to the part,
    whose pixels 0..<8 on each axis stay fixed, or to the image.
  - A layer too small for the corners: image M, scale 1, layout Small, center as U18. Corners shrunk on
    one axis or both, overlapping, or cut. Sample every 4 points along two rows and two columns, and say
    in the probe that these points may lie on an edge of a candidate.
  - Center partly outside, (0.5, 0.5, 1, 1), which D14 leaves undefined.

Sampling
- U22. Does `render(in:)` follow the filters? Image P with `resize` on a layer of 64×32, at x 4, 12, 20, 28, 36, 44,
  52, 60, y 16, for `magnificationFilter` `nearest`, `linear` and `trilinear`. Nearest gives a step at 32; a linear
  ramp between the pixel centers runs from 16 to 48; smoother filters differ from both. Repeat `nearest` and
  `linear` with the context's `interpolationQuality` set to `.none` and to `.high`, through a context the
  probe makes: which of the two settings wins?
- U23. Minification: an image of 64×64 whose pixel columns alternate black and white, on a layer of 16×16,
  for the three values of `minificationFilter`: one of the two colors, or a mean.

Composition
- U24. Image T over no background, over an opaque and over a half-transparent `backgroundColor`: source-over
  with premultiplied colors, and the background also where the image does not reach (`center`).
- U25. `opacity` 0.5 on a layer with a background and image A: faded as one group, as solid layers are, or
  one after the other. Over an opaque white host these differ.
- U26. Order: background, image, sublayer, border. A sublayer over part of the image, a border of 8
  points crossing both.
- U27. `cornerRadius` 24 with image A and `resize`: the image in the corner at (4, 4) without and with
  `masksToBounds`, and the background there without an image.
- U28. The color of an image in sRGB, of one in device gray, of one without alpha (`noneSkipLast`) and of one with
  alpha not premultiplied (`last`), each a flat mid color: converted or the same numbers.
- U29. Contents that are no `CGImage`: a `String`, a `UIImage`, and a `CGImage` made as an image mask.
  Drawn as nothing, as an image, or with some color.
- U30. `contents` set back to nil after an image: only the background is left.

`isOpaque`
- U31. True with image T: the same samples as false (D16), with and without a background.
- U32. True without contents, with no background and with a half-transparent one: unchanged, or made
  opaque.
- U33. A layer subclass whose `draw(in:)` fills only the left half. `render(in:)` with `isOpaque` false and
  true, before `display()` and after it: is the right half zeros or opaque black, and how often was
  `draw(in:)` called? Also whether `contents` is nil after `display()`.
- U34. A layer subclass with `contents` set to image A and `draw(in:)` overridden: which of the two is drawn.

## Not probed

- `contentsRect`, `contentsCenter` and `contentsScale` with NaN or infinity: setting each, reading it back and
  drawing image A with `resize` and `center` would settle them.
- What the screen shows as opposed to `render(in:)`. Only a screenshot of a window would tell.
- `minificationFilterBias` other than 0 with `trilinear`: the image of U23 with biases -1 and 1.
- These properties under a transform, and layers with a mask or filters: the layouts above with a
  rotation of 90 degrees, and with each such property set.

## Probe coverage

The public set records the raw constants and setter values, placement and clipping,
coordinate direction, cropped and nine-part contents, resolution and filters,
composition, image formats and opacity, including layers that draw their own content.
The holdout set samples value storage and image identity, placement, cropping,
resolution, nine-part scaling, filters, opacity and background composition,
overflow and rounded clipping, bounds origins, image formats and backing-store
drawing with variations in inputs, geometry, sample points or colors.
