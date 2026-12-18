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

State of this memo (2026-12-18): the original 29 public probes have oracle goldens, including
the two compile probes. The oracle answers below cite those public goldens by their table IDs.
The follow-up probes described under "Additional measurements" await oracle answers.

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

`api-docs/CoreGraphics.json` gets two entries here: `CGContext.setShouldAntialias(_:)` and
`CGContext.setAllowsAntialiasing(_:)`. The class `CGContext`, `CGPath` and every other member the
probes call are entered by `CoreGraphics/BitmapContext` and the color, geometry and transform
areas; this memo cites their pages only for what the bitmaps rest on.

This is a baseline area: nothing is declared under `Sources/` by this item.
On 2026-12-18, `make conform FILTER=CoreGraphics/EdgeCoverage` reported
`public 0/29 PASS (29 FAIL)`, with build errors because the CoreGraphics module
is absent on the target. The probes await `CGContext` and, where used, `CGPath`
from the later bitmap drawing implementation. See `docs/known-gaps.md`.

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

All coordinates below are zero-based memory row and column indices, and values are recovered
bytes from the indicated public golden.

- U1 (B1). The rectangle touches rows 4 through 9, establishing top-first memory order.
- U2 (B1). The left, right, bottom and top edge alpha bytes are 191, 31, 127 and 95,
  respectively, consistent with truncation of exact coverage times 255 for these offsets.
- U3 (B1). The bottom-left, top-left, bottom-right and top-right alpha bytes are 95, 71, 15
  and 11, consistent with truncating the exact products times 255.
- U4 (B3). Left, right, bottom and top alpha bytes are 229, 222, 178 and 86.
  The right byte exceeds truncation of exact coverage times 255 by one. The coordinate
  quantization grid and general edge rounding rule remain open.
- U5 (B3, B4). Direct and path rectangle fills differ: left edge 229 versus 230, top
  86 versus 87, bottom 178 versus 179. The right edge is 222 in both.
- U6 (B5). The slanted outline has many intermediate alpha values, including 1, 3, 17,
  145, 245 and 254. The sampling or area algorithm remains open.
- U7 (B7). Each horizontal outer row has exactly four fully covered pixels, columns 6
  through 9, consistent with radius 4. The curve approximation remains open.
- U8 (B9). The top nonempty row records 36, 131, 179, 179, 131, 36 in columns 5
  through 10. Left and right need not be byte-identical: row 6, columns 2 and 13 have
  alpha 14 and 13. The curve subdivision or approximation rule remains open.
- U9 (B1/B2, B5/B6, B7/B8, B9/B10, B11/B12). In all five pairs every half-opaque alpha
  equals the corresponding opaque alpha divided by two and rounded up at ties. Full
  coverage stores 128. Internal multiplication and quantization steps giving the same
  bytes are not distinguished by these pairs.
- U10 (B2, B6, B8, B10, B12). Red equals alpha in every half-opaque pixel. B2 records
  [128, 51, 0, 128] at full coverage and [6, 2, 0, 6] at the top-right corner.
  B6 records [1, 0, 0, 1] at row 6, column 13. Green's ratio to alpha is approximate
  after quantization. The general color rounding sequence remains open.
- U11 (B11, B17). Every RGBA pixel agrees between filling the clipped bitmap and
  directly filling the rounded path.
- U12 (B13). Column 2, rows 6 through 9 have alpha 63, consistent with the product
  of the two half-pixel coverages. Other overlapping fractions and their rounding remain open.
- U13 (B14, B16). B14 records [110, 58, 72, 182] at row 5, column 5 over the
  partly covered rectangle, [125, 76, 130, 255] at row 6, column 5 over the opaque
  rectangle, and [128, 51, 0, 128] at row 5, column 11 over empty memory.
  B16 keeps alpha 255 everywhere, recording [18, 54, 237, 255] at row 3, column 5
  and [128, 76, 127, 255] at row 5, column 5. These support source-over compositing
  with intermediate edge coverage. The exact integer rounding sequence remains open.
- U14 (B9, B10, B15). At row 3, column 5, the single opaque and half-opaque circle
  alphas are 36 and 18, and the repeated outline alpha is 51. At row 3, column 7
  the respective values are 179, 90 and 206. The increased alpha agrees with drawing
  each fill in turn rather than treating the repeated outline as one coverage. The
  exact integer rounding sequence remains open.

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
- U17 (A10). The clip made with antialiasing off yields exactly the A3 mask, with
  no intermediate byte. Changing the setting between clipping and filling remains open.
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
and a clip created with antialiasing off and filled with antialiasing on.

## Additional measurements

The following public follow-up probes use the same bitmap format, colors and memory order
as the original probes. They record every RGBA pixel unless noted otherwise. Their results
are pending; the distinctions below are arithmetic on the inputs and possible rules.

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
| U17 | `u17_clip_false_fill_true`, `u17_clip_true_fill_false` | A10 with the initial setting false or true, and the opposite setting applied after `clip()` and before `fill`. Records the A10 alpha map. |

- U4–U6: B3 and B4 supply the zero-offset references. Small offset changes can reveal
  plateaus and transitions in a quantized coordinate or coverage grid. Comparing each direct
  fill with its path counterpart tests whether they share a quantization rule. B5 supplies the
  zero-translation reference for the successive slanted-edge maps, which can expose steps
  associated with a sample grid.
- U7–U8: swapping the two radii changes the horizontal and vertical extents of the corners.
  Comparing both outlines to B7 tests how each radius affects coverage. Comparing the explicit
  ellipse path pixel by pixel with B9 tests whether the two public entry points rasterize its
  curve the same way.
- U9–U10: the fractional RGB channels avoid red equalling alpha and blue always being zero.
  Compare the full-coverage pixels with the source color times alpha and the partially covered
  pixels with the opaque reference scaled by alpha. Alpha 0.3 is not a binary fraction, so
  rounding alpha to a byte before multiplication can differ from rounding only the final result.
- U12: at the shared left edge of column 2, the clip and fill cover 0.75 and 0.375 of a pixel,
  or vice versa. Their product is 0.28125, while the geometric intersection is 0.375. Swapping
  the inputs also tests whether the clip and fill quantization steps are interchangeable.
- U13–U14: the two colors and alphas test different channel rounding combinations over both
  full and partial destination coverage. For repeated translucent fills with equal alpha a and
  geometric coverage c, unquantized source-over alpha is 1 − (1 − ac)². For the opaque-first
  cases it is 1 − (1 − c)(1 − ac). Each intermediate byte can instead be quantized before the
  next operation, giving potentially different final bytes.
- U17: compare the new maps with A1 and A10. If the clip edge is fixed at clip creation, only
  the initial setting should matter for this full-bitmap fill. If the edge follows the fill-time
  setting, the opposite maps should result.

## Not probed

- Whether a curve's approximation depends on the flatness [FL]: would need B9 at several values.
- Two clips whose edges share a pixel: B13 with a second clip in place of the filled rectangle.
- Shapes thinner than a pixel, and shapes reaching beyond the bitmap.
- Whether other sizes of bitmap, or other devices than the pinned simulator, rasterize alike.
