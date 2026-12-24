<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/EdgeCoverage

Spec memo for the antialiased edges of shapes filled into a bitmap `CGContext` (PROMPT.md §7.6
step 2). Documentation statements are own-words summaries of the cited pages.
"Unspecified" marks what the pages do not say. Probe names are relative to
`conformance/probes/CoreGraphics/EdgeCoverage/`.

The goldens of this area measure a rasterizer. `harness/raster-trial` draws the shapes of the
table "Bitmaps" with two candidate libraries and compares every pixel with them (ADR-0252). For that reason the probes here record edges on
purpose, against the advice of PROMPT.md §7.1 for other drawing probes. Drawing away from edges
belongs to `CoreGraphics/BitmapContext`.

The probes `c1_*` to `c6_*`, added later, are described in the CurveCoverage memo alone.

State of this memo (2026-12-18): all 56 public probes have oracle goldens: the 17 bitmaps B1 to
B17, the 10 controls A1 to A10, the 27 follow-up probes `u4_*` to `u17_*` and the 2 compile
probes. The oracle answers below cite public goldens only. "Probe by probe" tells for each one
what its golden records and what it leaves open. The area is closed to further probes; what stays
open is listed under "Not probed" with the inputs that would settle it.

## Sources

Fetched 2026-12-18, one page at a time (for the reference pages, their DocC data).

| Tag | Page |
|---|---|
| [SA] | https://developer.apple.com/documentation/coregraphics/cgcontext/setshouldantialias(_:) |
| [AA] | https://developer.apple.com/documentation/coregraphics/cgcontext/setallowsantialiasing(_:) |
| [INIT] | https://developer.apple.com/documentation/coregraphics/cgcontext/init(data:width:height:bitspercomponent:bytesperrow:space:bitmapinfo:)-10b3i |
| [INITU] | https://developer.apple.com/documentation/coregraphics/cgcontext/init(data:width:height:bitspercomponent:bytesperrow:space:bitmapinfo:)-4fkaf |
| [PML] | https://developer.apple.com/documentation/coregraphics/cgimagealphainfo/premultipliedlast |
| [RGB] | https://developer.apple.com/documentation/coregraphics/cgcolorspacecreatedevicergb() |
| [COL] | https://developer.apple.com/documentation/coregraphics/cgcontext/setfillcolor(red:green:blue:alpha:) |
| [FR] | https://developer.apple.com/documentation/coregraphics/cgcontext/fill(_:)-7a0rk |
| [FE] | https://developer.apple.com/documentation/coregraphics/cgcontext/fillellipse(in:) |
| [FP] | https://developer.apple.com/documentation/coregraphics/cgcontext/fillpath(using:) |
| [AP] | https://developer.apple.com/documentation/coregraphics/cgcontext/addpath(_:) |
| [CL] | https://developer.apple.com/documentation/coregraphics/cgcontext/clip(using:) |
| [RR] | https://developer.apple.com/documentation/coregraphics/cgpath/init(roundedrect:cornerwidth:cornerheight:transform:) |
| [EL] | https://developer.apple.com/documentation/coregraphics/cgpath/init(ellipsein:transform:) |
| [TR] | https://developer.apple.com/documentation/coregraphics/cgcontext/translateby(x:y:) |
| [RO] | https://developer.apple.com/documentation/coregraphics/cgcontext/rotate(by:) |
| [FL] | https://developer.apple.com/documentation/coregraphics/cgcontext/setflatness(_:) |
| [QC] | https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d/dq_context/dq_context.html |
| [QO] | https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d/dq_overview/dq_overview.html |
| [QP] | https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d/dq_paths/dq_paths.html |

## Scope

No entry of `api-docs/CoreGraphics.json` has this area. Those of `CGContext.setShouldAntialias(_:)`
and `CGContext.setAllowsAntialiasing(_:)`, whose compile probes are here, are in
`CoreGraphics/CGContext` with the class and its other members; those of `CGPath` are in
`CoreGraphics/CGPath`, and the rest in the color, geometry and transform areas. This memo
cites their pages only for what the bitmaps rest on.

The baseline run on 2026-12-18 reported `public 0/56 PASS (56 FAIL)` because CoreGraphics
was absent on the target. The target implementation now declares both antialiasing setters and
uses the U2–U5 rectangle coverage rules, U9–U10 source color rounding and U12 clip mask
multiplication. `make conform FILTER=CoreGraphics/EdgeCoverage` reported 36/56 PASS (20 FAIL)
on the Nashi target. All controls, compile probes, axis-aligned and rotated rectangle probes
pass. Curved edges follow `docs/spec/CoreGraphics/CurveCoverage.md`; with them the area, with that
memo's six `c*` probes, reports 62/63 PASS, and the one left is in `docs/known-gaps/CoreGraphics/EdgeCoverage.md`.

The axis-aligned rectangle rule recognizes the four geometric corners, including when the
outline is implicitly closed or includes redundant collinear vertices. The FreeType outline
rasterizer selected in ADR-0253 handles other contours, including slanted edges and curves
(curves as chords, CurveCoverage memo).
On straight-edged outlines it renders at 16 times device resolution (1/1024 device pixel
coordinate steps) and averages coverage back to device pixels, using clipped raster tiles of at
most 2048 by 2048 samples. Tile traversal is restricted to the outline's pixel bounds within
the bitmap. FreeType's span callback adds partial sums for the ends of each span and range
increments for its interior, without allocating a supersampled bitmap. A prefix sum per device
row produces the averaged coverage. Accumulation therefore costs one update per span and one
pass over the bounded device pixels, including when a span covers an entire row. This gives
substantially finer coordinates than the 1/255 byte coverage scale of U6, regardless of vertex
count or contour closure. The existing dense-contour
fallback, needed beyond FreeType's outline capacity, uses the same coordinate precision.
All six rotated-rectangle probes differ by at most one byte from their goldens in the revised
target run.
A regression run of
`make conform FILTER=CoreGraphics/BitmapContext` reported 227/230 PASS (3 FAIL),
with the same three nonfinite extent failures recorded in that area's known gaps.

Out of scope: strokes, line caps and joins, text, images, gradients, shadows, blend modes other
than normal, the even-odd rule, `setFlatness(_:)` [FL], other pixel formats.

## Documented behavior

- D1. A bitmap context starts with antialiasing on. [SA]
- D2. Whether to antialias is part of the graphics state, so saving and restoring the state
  carries it. [SA]
- D3. Whether antialiasing is allowed is a setting of the context outside the graphics state, so
  restoring the state does not bring it back. [AA]
- D4. Edges are smoothed only while both settings are true. [AA] [QC]
- D5. Smoothing gives the pixels around an outline intermediate colors. How they are computed is
  not told. [QC]
- D6. In the format "premultiplied, alpha last" the stored color components are already
  multiplied by alpha, and alpha is the last component. [PML] With 8 bits per component a pixel is
  four bytes: red, green, blue, alpha. [QC]
- D7. The caller may supply the memory, at least bytes-per-row times height bytes. [INIT]
- D8. User space has its origin at the lower left with y growing upward. [QO] A positive rotation
  is counterclockwise there. [RO]
- D9. Device RGB components are in 0...1, [COL] and device colors are not converted for output.
  [RGB]
- D10. A translucent color is laid over what is there as alpha times the new color plus one minus
  alpha times the old. [QP]
- D11. A corner of a rounded rectangle is a quarter of an ellipse whose axes the page equates with
  the corner width and height. [RR] An ellipse inscribed in a rectangle is made of Bézier curves,
  and a square rectangle gives a circle whose radius is half the side. [EL]
- D12. Clipping intersects the current path with the clipping path and then empties the current
  path. [CL] Filling a path also empties it. [FP]

## How every bitmap is made

- The probe owns the memory: width × height × 4 bytes, all zero before the context is made. The
  pages do not say what a context's own memory holds at first, and this keeps it out of the result.
- `bitsPerComponent` 8, `bytesPerRow` width × 4 (no padding), `CGColorSpaceCreateDeviceRGB()`,
  `bitmapInfo` `CGImageAlphaInfo.premultipliedLast.rawValue`. This is the initializer taking a
  `UInt32` [INITU]. Its page deprecates it from iOS 27.3 in favor of the one taking `CGBitmapInfo`
  [INIT]; the probes name the older one because the pinned simulator's SDK may lack the newer.
- The memory stays valid, and the context is not used, beyond the scope that owns the bytes.
- No antialiasing call, no state call and no transform other than those in the table.
- Record `pixels` with the kind `.sample`: an array of rows in memory order, each row an array of
  pixels, each pixel `[r, g, b, a]` with each byte divided by 255. The stored, premultiplied bytes
  are recorded and not divided by alpha. At six decimals each byte can be recovered as
  `(value * 255).rounded()`. Every pixel is recorded; the values follow no rule the pages give, so
  no selection of them may stand for the whole (R68).

## Bitmaps

Colors: **O** opaque `(1, 0.4, 0, 1)`; **H** half-opaque `(1, 0.4, 0, 0.5)`; **B** opaque
`(0, 0.2, 1, 1)`. Rectangles are `(x, y, width, height)` in user space. "Rounded r" is
`CGPath(roundedRect:cornerWidth:cornerHeight:transform:)` with both radii r and a nil transform,
added with `addPath(_:)`. The steps of a row are done in order.

| Id | Probe | Size | Steps |
|---|---|---|---|
| B1 | `b1_rect_quarters_opaque` | 12×12 | O; `fill` (2.25, 2.5, 6.875, 4.875) |
| B2 | `b2_rect_quarters_half` | 12×12 | H; the same rectangle |
| B3 | `b3_rect_tenths_opaque` | 12×12 | O; `fill` (2.1, 3.3, 6.77, 5.04) |
| B4 | `b4_rect_tenths_path` | 12×12 | O; the rectangle of B3 by `addRect`, then `fillPath()` |
| B5 | `b5_rotated_rect_opaque` | 16×16 | O; `translateBy(x: 7.75, y: 8.25)`; `rotate(by: CGFloat.pi / 6)`; `fill` (-5, -3, 10, 6) |
| B6 | `b6_rotated_rect_half` | 16×16 | H; the steps of B5 |
| B7 | `b7_rounded_rect_opaque` | 16×16 | O; rounded 4 of (2, 3, 12, 10); `fillPath()` |
| B8 | `b8_rounded_rect_half` | 16×16 | H; the steps of B7 |
| B9 | `b9_circle_opaque` | 16×16 | O; `fillEllipse` (2.5, 1.75, 11, 11) |
| B10 | `b10_circle_half` | 16×16 | H; the steps of B9 |
| B11 | `b11_rounded_clip_opaque` | 16×16 | rounded 5 of (2, 2, 12, 12); `clip()`; O; `fill` (0, 0, 16, 16) |
| B12 | `b12_rounded_clip_half` | 16×16 | the steps of B11 with H |
| B13 | `b13_rounded_clip_shared_edge` | 16×16 | rounded 4 of (2.5, 2, 11, 12); `clip()`; O; `fill` (2.5, 4.25, 8.25, 7.5) |
| B14 | `b14_half_circle_over_rect` | 16×16 | B; `fill` (2.5, 2.5, 8, 8); H; `fillEllipse` (5, 5, 9, 9) |
| B15 | `b15_half_over_same_circle` | 16×16 | B; `fillEllipse` (2.5, 1.75, 11, 11); H; the same ellipse |
| B16 | `b16_half_circle_over_full` | 16×16 | B; `fill` (0, 0, 16, 16); H; `fillEllipse` (2.5, 1.75, 11, 11) |
| B17 | `b17_rounded_clip_reference` | 16×16 | O; rounded 5 of (2, 2, 12, 12); `fillPath()` |

## Unspecified: questions and oracle answers

Each item names the bitmaps whose values tell its answers apart. "Coverage" is the share of a
pixel's square that the shape covers. The numbers given are arithmetic on the inputs, not
expectations.

- U1. Which row of the memory is the top one. The rectangle of B1 spans y 2.5 to 7.375: it touches
  rows 4 to 9 if the first row is the top, rows 2 to 7 if it is the bottom.
- U2. Whether an edge pixel's alpha is its exact coverage, and how it is rounded to a byte. In B1
  the exact coverages are 0.75 left, 0.125 right, 0.5 bottom and 0.375 top; times 255 these are
  191.25, 31.875, 127.5 and 95.625, so truncation, rounding and a coarser scale come out
  differently.
- U3. Whether a corner pixel has the product of its two edge coverages. B1: 0.375, 0.28125, 0.0625
  and 0.046875.
- U4. Whether edges are first moved to a grid finer than a pixel, and which. The tenths of B3 lie
  on no binary grid: exact coverage is 0.9 left, 0.87 right, 0.7 bottom and 0.34 top.
- U5. Whether `fill(_:)` gives the same bytes as filling the same rectangle as a path. B3 and B4.
- U6. How coverage on slanted edges is found (exact area or a count of sample points). B5: counting
  samples gives only multiples of one over the number of samples, exact area gives each edge pixel
  its own value. Its center is off the pixel grid, so few edge pixels repeat one another.
- U7. The exact outline of a rounded corner: the pages leave open whether the corner width is a
  radius or a whole axis, and how the quarter ellipse is approximated. B7. With radius 4 the
  straight part of the lower and upper edges is 4 long, with whole axis 4 it is 8.
- U8. How the curve of a circle is approximated. B9.
- U9. How coverage joins with the fill's own alpha: one multiplication or two roundings. B2, B6,
  B8, B10 and B12 against B1, B5, B7, B9 and B11; the byte of a fully covered pixel (127 or 128)
  is in each of them.
- U10. How the red and green bytes of a translucent pixel are premultiplied and rounded, and
  whether green stays in the ratio 0.4 to alpha at low coverage. The same pairs.
- U11. Whether a clip's edge gives the same bytes as filling the clip's path. B11 is made so that
  the clip alone has edges, and B17 fills the identical rounded path for a direct comparison.
- U12. How a clip edge and a shape edge in the same pixel combine. Along the straight part of the
  left edge of B13 (y from 6 to 10) both cover the right half of the pixel: the product of the
  coverages gives 0.25, their minimum or the true intersection 0.5.
- U13. How a translucent edge is blended over opaque, partly covered and empty pixels, and with
  what rounding. B14 has all three under one circle, B16 only opaque ones (whose alpha stays 255
  unless rounding loses some).
- U14. What shows along an outline drawn twice. B15: where both circles cover c of a pixel, D10
  applied to each fill in turn gives alpha 1 - (1 - c)(1 - 0.5c); treating them as one outline
  would give c.

### Oracle observations (U1–U14)

Coordinates are zero-based memory rows and columns; values are bytes recovered from the named
public golden. "Reproduces" means that the arithmetic given yields every byte of the named
goldens, checked by computation on 2026-12-18. It is a rule that fits these inputs, not a
statement of how CoreGraphics computes; another rule with the same bytes is not excluded.
⌊v⌋ is truncation, ⌊v⌉ rounding to the nearest integer with ties up.

- U1 (B1). The rectangle touches rows 4 through 9, so the first row in memory is the top one.
- U2 (B1). The left, right, bottom and top edge alpha bytes are 191, 31, 127 and 95:
  ⌊255 × coverage⌋ for these offsets, which are multiples of 1/8.
- U3 (B1, B3, B4 and the eight `u4_*`). A corner's alpha is ⌊a × b / 255⌋ of the alpha bytes a and
  b of its two edges. B1 has 95 (bottom left), 71 (top left), 15 (bottom right) and 11 (top right).
- U4 (B1, B3, A1, `u4_rect_direct_*`). For `fill(_:)`, moving each edge to the nearest multiple
  of 1/256, taking ⌊255 × coverage⌋ per axis and joining the axes as in U3 reproduces all seven
  goldens. Left and right bytes are 230 and 221 at offsets −2/1024 and −1/1024, and 229 and
  222 at 0, +1/1024 and +2/1024; the step falls where 256 × 2.1 passes a half. Which way an edge
  exactly halfway between two multiples goes is open.
- U5 (B4, `u4_rect_path_*`). Filling the rectangle as a path follows another rule. Left and right
  are 230 and 222 from −2/1024 to +1/1024, and 229 and 223 at +2/1024; top and bottom are 87 and
  179 in all five. With n = ⌊256 × fractional part of the edge⌋, an edge on the low side (left,
  bottom) gives 255 − n and one on the high side (right, top) gives n; joined as in U3 this
  reproduces the five goldens. Path edges that lie exactly on a multiple of 1/256 were not filled.
- U6 (B5, `u6_rotated_translation_*`). In all five bitmaps every alpha byte is less than 1 away
  from 255 times the exact area of the pixel inside the rotated rectangle. Some bytes are above
  it and some below (from −0.97 to +0.99), so it is not that area truncated. Each step of 1/64 to
  the right changes a byte by at most 4, as the exact area would. The fine values exclude a count
  over a small grid of sample points. How the last unit comes about is open.
- U7 (B7, `u7_rounded_radii_*`). The corner width and height are the two radii. B7 has four fully
  covered pixels in its outer rows, columns 6 through 9. With (2, 4) the curve touches two columns
  and four rows at each corner, with (4, 2) four columns and two rows; along the longer radius the
  bytes at the top left are 19, 139, 213, 243 and 19, 139, 212, 243. Bytes that mirror each other
  can differ by 1: row 4 of (2, 4) has 139 at column 2 and 138 at column 13. The sums of alpha over
  255 are 105.99, 112.87 and 112.87 pixels, where true quarter ellipses give 106.27, 113.13 and
  113.13. A model of the control points and chords that fits these probes to 1 byte is in the
  CurveCoverage memo (R0–R2).
- U8 (B9, `u8_circle_explicit_path`). `fillEllipse(in:)` and filling `CGPath(ellipseIn:)` agree in
  every pixel. The top nonempty row is 36, 131, 179, 179, 131, 36 in columns 5 through 10. Mirrored
  bytes can differ by 1 (row 6, columns 2 and 13: 14 and 13). The sum of alpha is 94.45 pixels, a
  true circle's 95.03. The CurveCoverage memo's R0–R2 fit this to 1 byte.
- U9, U10. One rule reproduces the single fills whose coverage byte k is known from an opaque
  twin: B2, B6, B8, B10, B12 and `u9_*`. First the premultiplied color becomes bytes,
  S = ⌊255 × component × alpha⌉ and ⌊255 × alpha⌉ for alpha. Then each byte of the pixel is
  ⌊S × k / 255⌉. Leaving S unrounded fails in all three `u9_*`. H gives S = [128, 51, 0, 128]; the
  color of `u9_*` gives [19, 38, 57, 64], [23, 46, 69, 77] and [57, 115, 172, 191] at alpha 0.25,
  0.3 and 0.75, which are the fully covered pixels.
- U10, opaque colors. Their pixels truncate instead: ⌊S × k / 255⌋ with k the pixel's own alpha
  reproduces the color bytes of B1, B3, B4, B5, B7, B9, B11, B13, B17, `u6_*`, `u7_*`, `u8_*`,
  `u12_*` and `u10_color_opaque_reference`. At alpha 127 the last has
  [38, 76, 114, 127], and its full pixel is [77, 153, 230, 255]. Whether an alpha below 1 whose
  byte is 255 counts as opaque is open.
- U11 (B11, B17). Filling the whole bitmap through the rounded clip and filling the rounded path
  agree in every pixel.
- U12 (B13, `u12_*`). On the straight part of the shared left edge (column 2, rows 6 through 9)
  alpha is 63 in B13 and 71 in both `u12_*`. These are ⌊clip byte × fill byte / 255⌋ with bytes
  127 and 127, and 191 and 95 in either order: the product of the coverages, not their
  intersection (0.375 would give 95). In the pixels where the clip is curved and the fill has an
  edge too (column 2, rows 4, 5, 10 and 11) the clip's own bytes were not recorded, so the rule is
  not checked there.
- U13, U14. A translucent fill with the bytes t of U9 over a stored pixel d gives, per component,
  t + ⌊d × (255 − t's alpha) / 255⌉. With d from the first fill by the rules above this reproduces
  every byte of B15, B16, `u13_*` and `u14_*`. Blending only once after the full-strength
  color is composed (a mix of old and new by k) does not. A repeated outline thus gets more opaque:
  at row 3, column 7 the single fills O and H have alpha 179 and 90, and B15 has 206.
- U13 (B14). The fill over a partly covered pixel is [110, 58, 72, 182] at row 5, column 5, over an
  opaque one [125, 76, 130, 255] at row 6, column 5, and over an empty one [128, 51, 0, 128] at
  row 5, column 11. For every pixel some coverage byte makes the rule above give the recorded
  bytes. That circle has no opaque twin, so its coverage is not known independently.

## Controls of antialiasing

Each draws the opaque O into an 8×8 bitmap made as above and records `alpha`, the rows of alpha
bytes divided by 255, with the kind `.sample`. The rectangle is (1.25, 2.375, 4, 3.875) unless
another is given; its edge coverages are 0.75 left, 0.25 right, 0.625 bottom and 0.25 top, so
edges lie on both sides of a half.

| Id | Probe | Steps | Asks |
|---|---|---|---|
| A1 | `a1_default` | `fill` | D1, the reference for the others |
| A2 | `a2_should_true` | `setShouldAntialias(true)`; `fill` | D1: the same as A1 |
| A3 | `a3_should_false` | `setShouldAntialias(false)`; `fill` | U15 |
| A4 | `a4_allows_true` | `setAllowsAntialiasing(true)`; `fill` | D4: the same as A1 |
| A5 | `a5_allows_false` | `setAllowsAntialiasing(false)`; `fill` | D4, U15 |
| A6 | `a6_allows_false_should_true` | `setAllowsAntialiasing(false)`; `setShouldAntialias(true)`; `fill` | D4: the second does not undo the first |
| A7 | `a7_should_restored` | `saveGState()`; `setShouldAntialias(false)`; `restoreGState()`; `fill` | D2 |
| A8 | `a8_allows_not_restored` | `saveGState()`; `setAllowsAntialiasing(false)`; `restoreGState()`; `fill` | D3 |
| A9 | `a9_should_false_tie` | `setShouldAntialias(false)`; `fill` (1.5, 2.5, 4, 3) | U16 |
| A10 | `a10_should_false_clip` | `setShouldAntialias(false)`; `addRect` of the usual rectangle; `clip()`; `fill` (0, 0, 8, 8) | U17 |

- U15. Which pixels an edge paints without antialiasing. If a pixel is painted when its center is
  inside, A3 paints columns 1 to 4; if when it is touched at all, columns 1 to 5; if when it is
  wholly inside, columns 2 to 4. Whether A5 answers as A3 does.
- U16. Which side owns a pixel whose center lies on an edge. In A9 all four edges pass through
  centers: columns 1 to 5 hold a center on or inside the rectangle, 2 to 4 strictly inside, and a
  half-open rule paints 1 to 4 or 2 to 5.
- U17. Whether the setting also governs the edge of a clip made while it is off. A10 holds
  intermediate values or it does not.

### Oracle observations (U15–U17 and D1–D4)

- U15 (A3, A5). Both paint rows 1 through 5 and columns 1 through 5 with alpha 255,
  every pixel touched by the tested rectangle. All other pixels are zero.
- U16 (A9). The tie rectangle paints rows 2 through 5 and columns 1 through 5,
  including pixels with centers on any of its edges. Every painted byte is 255.
- U17 (A10, `u17_*`). The setting at the moment of `clip()` decides the clip's edge. Made with
  antialiasing off, the clip gives exactly the A3 mask, also when it is on again for the fill.
  Made with it on and filled with it off, the map equals A1 in every pixel. The right edge, 0.25 of
  a pixel, then has 63 as `fill(_:)` gives it (U4), where the rule of U5 for a filled path would
  give 64. Only a rectangular clip was tried here.
- A1, A2, A4 and A7 agree at every pixel, supporting D1 and D2. A3, A5, A6 and A8
  agree at every pixel, supporting D3 and D4.

Compile probes, which reference the members with their types:
`compile_CGContext_setShouldAntialias` and `compile_CGContext_setAllowsAntialiasing`, each a
`(CGContext) -> (Bool) -> Void`. Both public goldens record `compiles: true`.

## Holdout coverage

Alternate dimensions, positions, and angles cover fractional rectangles, rotated rectangles,
rounded rectangles, circles, the shared edge of a rounded clip and a rectangle, and translucent
ellipses over rectangles. Other inputs cover the interaction of the two antialiasing settings and
the persistence of the context-wide setting across graphics-state restoration. Follow-up coverage
includes alternate fractional offsets and slanted-edge translations, unequal corner radii,
fractional color channels and alpha, unequal shared-edge coverages, repeated translucent fills,
and a clip created with antialiasing off and filled with antialiasing on. The per-probe
golden observations and remaining questions for this set are in the protected memo appendix
under `conformance/holdout/` for this area.

## Follow-up probes

They use the bitmap format, colors and memory order of the first set. Each records every RGBA
pixel under `pixels`, except the two `u17_*`, which record `alpha` as the controls do.

| Questions | Public probes | Steps and inputs |
|---|---|---|
| U4–U5 | `u4_rect_direct_minus_2`, `u4_rect_direct_minus_1`, `u4_rect_direct_plus_1`, `u4_rect_direct_plus_2` | B3 with x = 2.1 plus −2, −1, 1, 2 times 1/1024, respectively. |
| U4–U5 | `u4_rect_path_minus_2`, `u4_rect_path_minus_1`, `u4_rect_path_plus_1`, `u4_rect_path_plus_2` | B4 at the identical offsets. |
| U6 | `u6_rotated_translation_1` through `u6_rotated_translation_4` | B5 with translation x = 7.75 + n/64 for n = 1, 2, 3, 4. |
| U7 | `u7_rounded_radii_2_4`, `u7_rounded_radii_4_2` | B7 with corner width and height (2, 4) and (4, 2), respectively. |
| U8 | `u8_circle_explicit_path` | B9 using `CGPath(ellipseIn:transform:)` with nil transform, `addPath`, and `fillPath`. |
| U9–U10 | `u9_color_quarter`, `u9_color_three_tenths`, `u9_color_three_quarters`, `u10_color_opaque_reference` | B1 with RGB (0.3, 0.6, 0.9), at alpha 0.25, 0.3, 0.75 and 1 respectively. |
| U12 | `u12_shared_edge_wide_clip`, `u12_shared_edge_wide_shape` | B13 with (clip x, fill x) = (2.25, 2.625) or (2.625, 2.25). Other coordinates and dimensions unchanged. |
| U13–U14 | `u13_circle_over_opaque_three_tenths`, `u13_circle_over_opaque_three_quarters` | B15 with the second fill alpha 0.3 or 0.75. |
| U13–U14 | `u14_repeated_translucent_three_tenths`, `u14_repeated_translucent_three_quarters` | B15 with both fill alphas 0.3 or both 0.75. |
| U17 | `u17_clip_false_fill_true`, `u17_clip_true_fill_false` | A10 with the initial setting false or true, and the opposite setting applied after `clip()` and before `fill`. |

## Probe by probe

What each public golden records, and the question it leaves open. Bytes are alpha unless four are
given. "None" means that the golden answers what it was made for; the bounds of the answer are in
the observation named by the question. Every open point here recurs under "Not probed", with the
inputs that would settle it, except where the cell says that another golden answers it.

| Probe | The golden records | Leaves open |
|---|---|---|
| `b1_rect_quarters_opaque` | Edges 191 left, 31 right, 127 bottom, 95 top; rows 4 to 9 touched | U4: offsets off the 1/256 grid (answered by B3 and `u4_*`) and halfway on it |
| `b2_rect_quarters_half` | B1's alpha halved, ties up: 96, 16, 64, 48; full pixel [128, 51, 0, 128] | U9: alphas other than a half (answered by `u9_*`) |
| `b3_rect_tenths_opaque` | Edges 229, 222, 178, 86 | U4: where the steps lie (answered by `u4_rect_direct_*`) |
| `b4_rect_tenths_path` | Edges 230, 222, 179, 87, not B3's | U5: path edges on multiples of 1/256 |
| `b5_rotated_rect_opaque` | Slanted edges with 38 distinct intermediate alpha bytes, each less than 1 from the exact area | U6: what decides the last unit |
| `b6_rotated_rect_half` | B5's alpha halved, ties up; a pixel of alpha 1 is [1, 0, 0, 1] | U6, as B5; nothing further on color |
| `b7_rounded_rect_opaque` | Top row 38, 174, 242, four of 255, 242, 174, 38 | U7: control points and subdivision |
| `b8_rounded_rect_half` | B7 halved, ties up: 19, 87, 121, four of 128 | U7, as B7; nothing further on color |
| `b9_circle_opaque` | Top row 36, 131, 179, 179, 131, 36; a mirrored pair 14 and 13 | U8: control points and subdivision; flatness |
| `b10_circle_half` | B9 halved, ties up: 18, 66, 90, 90, 66, 18 | U8, as B9; nothing further on color |
| `b11_rounded_clip_opaque` | The same bytes as B17 | U11 for clips other than this rounded path |
| `b12_rounded_clip_half` | B11 halved, ties up | U11, as B11; nothing further on color |
| `b13_rounded_clip_shared_edge` | 63 where both edges cover half; 17 and 56 where the clip curves | U12: the rule in the curved pixels |
| `b14_half_circle_over_rect` | One translucent edge over empty, partly covered and opaque pixels | U13: the circle's own coverage bytes, not recorded apart |
| `b15_half_over_same_circle` | 51 and 206 where O alone has 36 and 179; full pixel [128, 76, 127, 255] | U14: second alphas other than a half (answered by `u13_*`) |
| `b16_half_circle_over_full` | Alpha 255 everywhere; [18, 54, 237, 255] at row 3, column 5 | None (U13) |
| `b17_rounded_clip_reference` | The rounded path filled directly, the reference for B11 | U7, for radius 5 |
| `a1_default` | Edges 191 left, 63 right, 159 bottom, 63 top | None (D1) |
| `a2_should_true` | A1's map | None (D1) |
| `a3_should_false` | 255 in rows 1 to 5, columns 1 to 5; nothing between 0 and 255 | U15 for slanted or curved edges |
| `a4_allows_true` | A1's map | None (D4) |
| `a5_allows_false` | A3's map | U15, as A3 |
| `a6_allows_false_should_true` | A3's map | None (D4) |
| `a7_should_restored` | A1's map | None (D2) |
| `a8_allows_not_restored` | A3's map | None (D3) |
| `a9_should_false_tie` | 255 in rows 2 to 5, columns 1 to 5 | U16: edges exactly on pixel borders |
| `a10_should_false_clip` | A3's map | U17: a change before the fill (answered by `u17_*`); clips that are not rectangles |
| `u4_rect_direct_minus_2` | Edges 230, 221, 178, 86 | U4: an edge exactly halfway between multiples of 1/256 |
| `u4_rect_direct_minus_1` | The same bytes as at −2 | U4, the same |
| `u4_rect_direct_plus_1` | B3's bytes: 229, 222, 178, 86 | U4, the same |
| `u4_rect_direct_plus_2` | B3's bytes | U4, the same |
| `u4_rect_path_minus_2` | B4's bytes: 230, 222, 179, 87 | U5: edges on multiples of 1/256 |
| `u4_rect_path_minus_1` | B4's bytes | U5, the same |
| `u4_rect_path_plus_1` | B4's bytes | U5, the same |
| `u4_rect_path_plus_2` | Edges 229, 223, 179, 87 | U5, the same |
| `u6_rotated_translation_1` | Row 7, column 2: 168 (B5: 171); row 3, column 11: 31 (B5: 28) | U6: what decides the last unit |
| `u6_rotated_translation_2` | The same two pixels: 165 and 33 | U6, the same |
| `u6_rotated_translation_3` | The same two pixels: 161 and 36 | U6, the same |
| `u6_rotated_translation_4` | The same two pixels: 158 and 39 | U6, the same |
| `u7_rounded_radii_2_4` | Column 2 from the top: 19, 139, 213, 243, then 255 | U7: control points and subdivision |
| `u7_rounded_radii_4_2` | Row 3 from the left: 19, 139, 212, 243, then 255 | U7, the same |
| `u8_circle_explicit_path` | B9's bitmap, pixel for pixel | U8: control points and subdivision |
| `u9_color_quarter` | Full pixel [19, 38, 57, 64]; left edge [14, 28, 43, 48] | None (U9, U10) |
| `u9_color_three_tenths` | Full pixel [23, 46, 69, 77]; left edge [17, 34, 52, 58] | None (U9, U10) |
| `u9_color_three_quarters` | Full pixel [57, 115, 172, 191]; left edge [43, 86, 129, 143] | None (U9, U10) |
| `u10_color_opaque_reference` | Full pixel [77, 153, 230, 255]; left edge [57, 114, 172, 191] | U10: alphas just below 1 |
| `u12_shared_edge_wide_clip` | Shared edge 71; 30 and 66 where the clip curves | U12: the rule in the curved pixels |
| `u12_shared_edge_wide_shape` | Shared edge 71; 11 and 61 where the clip curves | U12, the same |
| `u13_circle_over_opaque_three_tenths` | Full pixel [77, 67, 178, 255]; [11, 11, 34, 45] at row 3, column 5 | None (U13) |
| `u13_circle_over_opaque_three_quarters` | Full pixel [191, 90, 64, 255]; [27, 17, 32, 59] at row 3, column 5 | None (U13) |
| `u14_repeated_translucent_three_tenths` | Full pixel [77, 41, 54, 131]; [11, 6, 11, 22] at row 3, column 5 | None (U14) |
| `u14_repeated_translucent_three_quarters` | Full pixel [191, 87, 48, 239]; [27, 15, 24, 51] at row 3, column 5 | None (U14) |
| `u17_clip_false_fill_true` | A3's map | U17: clips that are not rectangles |
| `u17_clip_true_fill_false` | A1's map | U17, the same |
| `compile_CGContext_setShouldAntialias` | `compiles: true` | None |
| `compile_CGContext_setAllowsAntialiasing` | `compiles: true` | None |

## Not probed

- The curve construction, chords and coverage (U7, U8) beyond the fit of the CurveCoverage memo,
  which lists the inputs that would tell its candidates apart.
- Whether a curve's approximation depends on the flatness [FL]: would need B9 at several values.
- What decides the last unit on slanted and curved edges (U6): would need single triangles whose
  area in a pixel is known and steps by less than 1/255. Equivalent rotated rectangles made
  with explicit line segments, a subdivided edge, an implicit closing edge or separate disjoint
  contours would also distinguish whether path construction changes the edge bytes.
- `fill(_:)` with an edge exactly halfway between two multiples of 1/256, and `fillPath()` with
  edges on multiples of 1/256 (U4, U5): would need B1 as a path, and B1 moved by 1/512.
- A fill alpha between 254.5/255 and 1 (U10): would need B1 at alpha 0.999.
- A curved clip edge and a fill edge in one pixel (U12): would need B13 and the two `u12_*` with
  the whole bitmap filled, to give the clip's own bytes.
- Antialiasing changed between `clip()` and the fill for a clip that is not a rectangle (U17):
  would need the two `u17_*` with the rounded path of B11.
- A clip made of another path, compared with filling that path (U11): would need B11 and B17 with
  the ellipse of B9 and with the rotated rectangle of B5.
- The circle of B14 alone in O (U13): would give the coverage bytes its blending rests on.
- Slanted and curved edges without antialiasing (U15), and edges exactly on pixel borders (U16):
  would need A3 with the shapes of B5 and B9, and with the rectangle (1, 2, 4, 3).
- Two clips whose edges share a pixel: B13 with a second clip in place of the filled rectangle.
- Shapes thinner than a pixel, and shapes reaching beyond the bitmap. For a path with both
  parallel edges in one pixel, the implementation subtracts their quantized fractions; a
  rectangle narrower than 1/256 pixel at varying offsets would distinguish that choice.
- For the unobserved ties in U4, rounding uses nearest with ties away from zero after clipping
  to the bitmap. For path fills on grid lines the U5 fraction formula is used, with a whole
  covered pixel giving 255. For nonrectangular shapes without antialiasing, nonzero rasterized
  coverage is promoted to 255 pending the U15 observations above.
- Several fractional rectangles in a single `fill(_:)` array or path: the single-rectangle rule
  does not determine coverage for overlapping contours. The existing outline rasterizer handles
  these paths; two overlapping subpixel rectangles would distinguish union and per-fill coverage.
- Whether other sizes of bitmap, or other devices than the pinned simulator, rasterize alike.
