<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Shadows

Spec memo for shadows in a bitmap `CGContext` (PROMPT.md §7.6 step 2, a baseline area: nothing
under `Sources/`). Documentation statements are own-words summaries of the cited pages.

State of this memo (2026-12-19): no probe of this area has run on the oracle. Everything under
"Unspecified" is a question; the numbers there are arithmetic on the inputs, not expectations.
Facts cited as `BitmapContext` U*n* or `BlendModes` U*n* are oracle answers recorded in
[BitmapContext.md](BitmapContext.md) and [BlendModes.md](BlendModes.md) with their goldens.

## Sources

Fetched 2026-12-19, one page at a time (for the reference pages, their DocC data). `C` stands for
`https://developer.apple.com/documentation/coregraphics/cgcontext`, `Q` for
`https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d`
(the archived Quartz 2D Programming Guide).

| Tag | Page |
|---|---|
| [plain] | C/setshadow(offset:blur:) |
| [color] | C/setshadow(offset:blur:color:) |
| [save] | C/savegstate() |
| [image] | C/makeimage() |
| [draw] | C/draw(_:in:bytiling:) |
| [Qsh] | Q/dq_shadows/dq_shadows.html |
| [Qlayers] | Q/dq_trans_layers/dq_trans_layers.html |

## Scope

The entries of `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/Shadows"` are the two methods:

- `CGContext.setShadow(offset:blur:)`, compile probe `compile_CGContext_setShadow_offset_blur`,
  type `(CGContext) -> (CGSize, CGFloat) -> Void`;
- `CGContext.setShadow(offset:blur:color:)`, compile probe
  `compile_CGContext_setShadow_offset_blur_color`, type
  `(CGContext) -> (CGSize, CGFloat, CGColor?) -> Void`.

Neither page shows a default argument. The pages give no version for tvOS, so the entries have none.

- The probes also use filling, clipping, transforms and the state stack
  (`CoreGraphics/BitmapContext`), stroking (`CoreGraphics/Stroke`), layers
  (`CoreGraphics/BlendModes`), `makeImage()` (`CoreGraphics/CGImage`) and `draw(_:in:)`, the
  call of [draw] with its tiling argument left at `false` (`CoreGraphics/ImageDrawing`). Those
  areas enter them; this one does not list them again.
- Elsewhere: shadows in contexts that UIKit makes, whose y offset [Qsh] describes as pointing down
  (`UIKit/UIGraphicsImageRenderer`); shadows of layers and views (QuartzCore, UIKit).

## Documented behavior

- D1. A shadow is painted beneath the object and displaced from it by an x and a y offset. A blur of
  0 gives a hard edge, a larger one a soft edge. Text casts shadows too. [Qsh] [Qlayers]
- D2. Once a shadow is set, everything drawn afterwards casts one. [plain] [Qsh]
- D3. `setShadow(offset:blur:)` uses black with alpha 1/3 in device RGB. [plain] [Qsh]
- D4. `setShadow(offset:blur:color:)` uses the given color, whose alpha may be below 1. `nil` turns
  shadows off. [color] A fully transparent color does so as well. [plain]
- D5. The blur is a number that is not negative. [plain] [color] No page says what it measures.
- D6. A positive x offset goes right. In a bitmap context made with Core Graphics, also on iOS, a
  positive y offset goes up. [Qsh]
- D7. The pages differ on the space of the offset. [color] places it in base space and [Qsh] says
  that the current transformation does not affect how shadows are drawn; [plain] speaks of a
  translation of the context's coordinate system (U3).
- D8. The shadow is part of the graphics state, so a restore brings back the earlier one; restoring
  a state saved before any shadow was set turns shadows off. [plain] [save] [Qsh]
- D9. Beginning a transparency layer turns the shadow off inside it. At the end the group is
  composited under the context's shadow and clip and casts one shadow as a unit; without a layer
  each object casts its own. [Qlayers]

No page speaks of how the shadow depends on the object's alpha, the global alpha, the blend mode or
the clip, nor of blur values outside the stated range.

## How the probes record

- As in `CoreGraphics/BitmapContext`: RGBA, 8 bits per component, device RGB, `premultipliedLast`,
  64×64, stored premultiplied bytes divided by 255 and recorded as `.sample`. The first row in
  memory is the top one (`BitmapContext` U1), so the pixel whose lower-left corner is `(x, y)` in
  the untransformed space is at row `63 - y`, column `x`. Samples below are named by that `(x, y)`.
- Zero-blur samples keep at least 1.5 points from every edge of the object, of its shadow, of
  the clip and of every place where a candidate answer would put the shadow. U18 additionally
  samples directly beside the degenerate rectangle and its candidate shadow to detect thin marks.
- Every zero-blur drawing probe also samples a pixel away from the object and candidate shadows.
  Measures also record the top-left pixel, which may itself receive shadow at very large blurs.
- Colors: **O** opaque `(1, 0.4, 0, 1)`; **H** `(1, 0.4, 0, 0.5)`; **K**, the shadow color unless
  another is named, `(0, 0.2, 1, 0.6)`; **G**, the ground where there is one,
  opaque `(0.8, 0.6, 0.2, 1)`, painted over the whole bitmap before a shadow is set.
- Two layouts serve most questions. Rectangles are `(x, y, width, height)`.
  - **Apart**: object (12, 12, 12, 12), offset (24, 16), shadow (36, 28, 12, 12). Samples: object
    (18, 18), shadow (42, 34), neither (6, 50). When (-8, 30) is another candidate offset,
    sample (10, 48) within that candidate and (56, 6) outside both candidates.
  - **Overlap**: object (16, 16, 24, 24), offset (12, 12), shadow (28, 28, 24, 24). Samples: object
    alone (22, 22), both (34, 34), shadow alone (46, 46), neither (6, 58).

## Unspecified: zero blur

Each is "Unspecified: confirm with a probe". All use blur 0.

- **U1. Default state and default color.** Whether a new context has no shadow: Apart with no
  shadow call. The bytes D3 gives: Apart with `setShadow(offset:blur:)` on a transparent bitmap,
  where 1/3 is alpha 85, and over G.
- **U2. Direction and unit of the offset.** The object (26, 26, 12, 12) with each of the offsets
  (24, 16), (-24, 16), (24, -16) and (-24, -16), in four probes. The shadow is centered at (56, 48),
  (8, 48), (56, 16) or (8, 16); each probe samples all four.
- **U3. The offset under a transformation**, for *both* functions, since their pages differ (D7).
  The candidates are an offset in device pixels, in user space as it is when the shadow is set, and
  in user space as it is when the object is drawn.

  | Case | CTM steps and object | Offset | Sample if device | Sample if user |
  |---|---|---|---|---|
  | translated | `translateBy(x: 10, y: 6)`; (4, 4, 12, 12) | (24, 20) | (44, 36) | the same |
  | scaled | `scaleBy(x: 2, y: 2)`; (4, 4, 8, 8) | (10, 14) | (22, 28) | (40, 46) |
  | mirrored | `translateBy(x: 0, y: 64)`; `scaleBy(x: 1, y: -1)`; (8, 24, 12, 12) | (20, 16) | (34, 50) | (34, 18) |
  | rotated | `translateBy(x: 40, y: 8)`; `rotate(by: .pi / 2)`; (4, 4, 12, 12) | (18, 4) | (48, 22) | (26, 36) |

  The translated case is a control: a displacement has no origin. In the others the shadow is set
  after the steps and before the object is filled.
- **U4. When the space is fixed.** The scaled case with the shadow set *before* `scaleBy`, and with
  the shadow set under the scale and the scale then undone by `scaleBy(x: 0.5, y: 0.5)` before
  filling (8, 8, 16, 16), the same device rectangle. With U3 scaled, the three candidates answer
  "user" in none, in the second only, or in the first only of these two.
- **U5. Alpha of the object and the global alpha.** Overlap on a transparent bitmap with K, for: O;
  H; O under `setAlpha(0.5)`; H under `setAlpha(0.5)`. Where the shadow is alone its alpha is 0.6 if it
  ignores the object, 0.3 if it is multiplied once by 0.5, and 0.15 if by both. A fifth probe sets
  the global alpha before the shadow, a sixth after it, to tell whether the order counts.
- **U6. Under a translucent object.** In the four probes of U5 the sample (34, 34) tells whether the
  shadow shows through. For H, if the shadow's alpha is 0.3, the pixel has alpha 0.65 when the
  object is laid over the shadow and 0.5 when the shadow is cut away beneath it.
- **U7. Offset (0, 0) with blur 0.** Whether it still casts a shadow directly beneath: H in (16, 16,
  24, 24) with K, sampled at (28, 28), against the same without a shadow. With O nothing can show.
- **U8. Blend mode.** Overlap with H and K over G, under `normal`, `multiply`, `copy`, `clear`,
  `destinationOver`, `sourceIn` and `xor`. Whether the mode applies to the shadow at all, and
  whether shadow and object are composited one after the other or first joined under `normal`.
  Under `copy`, (34, 34) has alpha 0.5 in the first case and 0.65 in the second; (46, 46) stays
  opaque if the shadow ignores the mode. The sample that neither covers tells whether modes that erase
  outside the source reach beyond it, which they do not for a fill alone (`BlendModes` U10).
- **U9. Clip.** Apart with a clip that holds only the shadow's half, `clip(to:)` (32, 0, 32, 64):
  whether an object that the clip hides still casts its shadow. Apart with a clip to the left half:
  whether the shadow is clipped. Apart with the object wholly outside the bitmap, at
  (-20, 12, 12, 12) and offset (40, 0): shadow at (26, 18) or none. One more probe sets the clip
  before and one after `setShadow`.
- **U10. State stack.** Each case fills a fresh object after the calls, in a place of its own:
  restoring to no shadow; restoring to a black shadow after a colored one was set inside; two
  nested saves with three different offsets, filled after each restore; an unmatched
  `restoreGState()` after a shadow was set.
- **U11. Replacing and turning off.** After K was set with offset (24, 16): the same method with `nil`;
  with a color of alpha 0; `setShadow(offset:blur:)` with another offset, which shows whether the
  color goes back to black; `nil`, then `setShadow(offset:blur:)`; `nil`, then K again. Samples at
  the place of either offset.
- **U12. Color spaces of the shadow color.** K as a gray color (0.25, alpha 0.6) and as an sRGB color
  with K's components. Fill colors of these kinds arrive unconverted (`BitmapContext` U10, U11).
  Alpha 1 in device RGB is recorded too, for the shadow's bytes without a product.

### What casts, and as how many objects

- **U13. One call with several shapes.** `fill(_:)` with the two disjoint rectangles (8, 8, 12, 12)
  and (28, 8, 12, 12), offset (20, 0), color O and shadow K. The first one's shadow falls exactly on
  the second one: (34, 14) is O if all objects of one call lie above all shadows. To tell this from shapes
  painted in order, the array is also given in the reverse order, where a separate shadow
  would be painted on top of the finished rectangle. Against it, two `fill(_:)` calls in either order.
- **U14. Holes.** A path of the rectangle (8, 8, 36, 36) with the hole (18, 18, 16, 16), filled with
  `.evenOdd`, offset (16, 0): the shadow of the hole spans x 34 to 50, y 18 to 34. Samples: (26, 26),
  where the shadow of the left bar, x 24 to 34, shows through the hole; (47, 26), in the shadow's
  hole beyond the object; (56, 26), the shadow of the right bar, x 50 to 60.
- **U15. Strokes.** With line width 6 and stroke color O: `stroke(_:)` of (10, 10, 24, 24) with
  offset (24, 20), whose shadow is a frame with an open middle, sampled on the lower side at
  (40, 30) and in the middle at (46, 42); `strokePath()` of a line; a line of width 3 under
  `scaleBy(x: 2, y: 2)`, for U3 with a stroke; two crossing lines in one path with a translucent
  stroke color, for whether the crossing casts a darker shadow.
- **U16. Filling and stroking at once.** `drawPath(using: .fillStroke)` of (12, 12, 24, 24), width 8,
  fill O, stroke opaque `(0, 0.6, 0.2, 1)`, offset (12, 0), shadow K: whether the stroke casts a shadow on
  the fill, which the left side (x 8 to 16) would put at x 20 to 28. The sample is (24, 24). Also
  with both colors at alpha 0.5. The shadow alone is sampled at (46, 24).
- **U17. Images.** The image is made by `makeImage()` from a second 16×16 context of the same format
  and drawn with `draw(_:in:)` at its own size, with `interpolationQuality` `.none`:
  - opaque O at (16, 16) with offset (24, 16): whether an image casts as a rectangle of its size does;
  - the left half O, the right half transparent, offset (0, 24): whether the shadow follows the image's alpha
    or its rectangle;
  - H throughout at (16, 16) with offset (8, 8), sampled at (20, 20) for the object alone, (28, 28)
    for both and (36, 36) for the shadow alone: the shadow's alpha and whether it shows through (U5, U6);
  - opaque, drawn in a rectangle of twice its size; and under `scaleBy(x: 2, y: 2)` (U3);
  - opaque under `setAlpha(0.5)`, and with the plain method's black.
- **U18. Clearing and empty shapes.** `clear(_:)` over G in Apart: whether it casts. `fill(_:)` of a
  rectangle of width 0 and `fillPath()` of an empty path: whether anything appears at the place of
  the shadow. For width 0, also sample (11, 18), (12, 18), (35, 34) and (36, 34), on both sides
  of the object and candidate shadow lines.
- **U19. Layers.** Two overlapping O rectangles, (8, 8, 20, 20) and (18, 18, 20, 20), with offset
  (12, 0) and K. The second is filled before the first. Without a layer the shadow of the first, x 20
  to 40, y 8 to 28, then falls on the second, sampled at (34, 23); in a layer that sample is O by D9. Further: whether the shadow is off
  inside a layer, read after the end from a layer begun under a `clip` that holds both; whether a shadow
  set inside casts within the group as well as the outer one; whether the outer shadow is in force
  again for an object drawn after the end; the outer shadow with `setAlpha(0.5)` before the layer;
  and the offset when the CTM is scaled before the layer begins, and when it is scaled inside only.

## Blurred shadows: a measure

These goldens measure a filter, as those of [EdgeCoverage.md](EdgeCoverage.md) measure a rasterizer.
Their values follow no rule the pages give, so each lists all its stated points and no
selection may stand for them (R68). An implementation is compared with them and its largest difference
is reported; which of them a later item must meet is for that item to decide.

The shadow is black with alpha 1 and is given with the color method unless stated, so that the
alpha byte is the filter's output. The object is O, lies inside the bitmap, and is displaced from its
shadow far enough that the recorded pixels leave it out. M1's shadow is 48 high, so at the larger blurs
its upper and lower edges may reach the recorded row too.

| Id | Object and shadow | Blur | Recorded |
|---|---|---|---|
| M1 | an edge: object (8, 8, 48, 48) in a 160×64 bitmap, offset (72, 0), so the shadow's left edge is at x = 80 and its right one at 128 | 0, 1, 2, 3, 4, 5, 8, 10, 16 | alpha of row y = 32, all x from 56 to 159 |
| M2 | an impulse: object one pixel, (8, 32, 1, 1), in a 96×64 bitmap, offset (48, 0) | 2, 4, 8 | alpha of all pixels with x from 40 to 72, y from 16 to 48 |
| M3 | a corner: object (4, 16, 24, 24) in a 96×64 bitmap, offset (40, 0) | 4, 10 | alpha of all pixels with x from 32 to 95 and y from 0 to 63 |
| M4 | M1 under `scaleBy(x: 2, y: 2)` with the object (4, 4, 24, 24), the same in device pixels; offsets (72, 0) and (36, 0) in two probes, one of which puts the shadow where M1 has it, whichever way U3 is answered | 4, 8 | as M1 |
| M5 | M1 with the plain method; with K; with object H | 4 | all four bytes, as M1 |
| M6 | M1 with a fractional offset (72.5, 0.25) | 0, 4 | as M1 |
| M7 | a horizontal line stroked with width 4 from (8, 32) to (40, 32) in a 112×64 bitmap, offset (56, 0) | 4 | alpha of column x = 80, all y, and of row y = 32, all x from 48 |
| M8 | a 16×16 opaque image at (8, 24), 96×64 bitmap, offset (48, 0) | 4 | alpha of row y = 32, all x from 32; and the same from a filled rectangle |

Questions, each "Unspecified: confirm with a probe":

- **U20. What the blur measures.** M1 gives the width of the transition and M2 the kernel: whether the
  reach is the blur, twice or half of it, and whether the profile is that of a Gaussian (and which standard
  deviation per unit of blur) or of repeated box averages, whose reach is finite.
- **U21. Symmetry and loss.** Whether the two edges of M1 mirror each other, whether the middle stays
  at 255 and where the profile becomes 0. Whether M2 is the product of its middle row and column,
  and equal in all directions as a Gaussian is. The sum of M2's bytes against 255 tells rounding loss.
- **U22. Blur and transformation.** Whether M4 with blur 4 equals M1 with blur 4, or with blur 8.
- **U23. Color.** Whether M5's pixels are the color's bytes scaled by the same profile as M1, and
  whether the object's alpha enters before or after the filter.
- **U24. Fractional offsets.** Whether the shadow moves by whole pixels or in between. With blur 0 the
  pixel at x = 80 has alpha 0 or 255 in the first case and about 127 in the second.
- **U25. Strokes and images.** Whether M7 and M8 go through the same filter. M8's two records are equal or not.

### Blur outside the stated range

- **U26. Negative blur.** M1 with blur -4: equal to blur 0, to blur 4, or no shadow at all; the three
  rows separate them. Whether the call changes an earlier shadow: set offset (24, 16), then
  offset (-8, 30) with blur -4, sampled in the middle of both places.
- **U27. `NaN` and infinity.** `blur` as `CGFloat.nan` and `CGFloat.infinity`, and an offset
  with one component of either, each in a probe of its own, in Apart: whether the call and the
  following fill return, whether the object itself is still painted, and whether a shadow is at the
  stated place. If a process ends, only that and the precondition are recorded (R66).
- **U28. A large blur.** M1 with blurs 64, 100, 500 and 1000: whether the blur is limited to a
  maximum, from which on the rows no longer change. Alpha of row y = 32, all x from 56.

## Probe coverage

Public compile probes check both overloads. Public drawing probes record the questions U1–U28
and the measures M1–M8. Records use lower-left coordinates, with measure rows in increasing y
and their entries in increasing x. The image source is explicitly cleared before it is painted.

The holdout for this area samples the default and explicit shadow colors, offset direction and
transforms, the time at which an offset's space is fixed, object and global alpha, coincident
shadows, blend modes, clipping, state restoration and replacement, color spaces, arrays of
rectangles, holes, strokes, combined fill and stroke, image masks and translucency, clearing,
transparency layers, and blurred edges, impulses, corners and images. These behaviors have
public counterparts with different inputs. Full sources are in the protected
`conformance/holdout/` tree.

## Not probed

Each is "Unspecified: confirm with a probe"; the inputs named would settle it.

- Shadows of text, gradients, shadings and patterns: Apart with each of them clipped to the object's rectangle, and
  whether the clip then hides the shadow.
- Shadows with `setShouldAntialias(false)`: M1 with blur 0 and the offset of M6, with the setting on and off.
- Other pixel formats: U5 in a gray and a `noneSkipLast` context.
- `setShadow` with a pattern color or one in CMYK or a wide-gamut space: Apart with such a color.
- Blur at the edge of the clip and of the bitmap: M3 with a clip through the blurred zone, against
  M3 without one, for whether the filter sees what the clip hides.
