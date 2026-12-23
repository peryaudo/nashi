<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Shadows

Spec memo for shadows in a bitmap `CGContext` (PROMPT.md §7.6 step 2, a baseline area: nothing
under `Sources/` then). Documentation statements are own-words summaries of the cited pages.

State of this memo (2026-12-22): all 186 public probes have oracle goldens. The questions below
describe the inputs and alternatives; the oracle observations give the answers and cite the
public goldens by basename under `conformance/goldens/CoreGraphics/Shadows/`.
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

Both `setShadow` entries in `api-docs/CoreGraphics.json` belong to `CoreGraphics/CGContext`.
The ownership table in [CGContext.md](CGContext.md) assigns their behavior to this area.
`CoreGraphics/Shadows` has no API entries of its own. Its two compile probes record the
same signatures as the compile probes named by the CGContext entries:

- `CGContext.setShadow(offset:blur:)`, type `(CGContext) -> (CGSize, CGFloat) -> Void`.
  The entry names `CoreGraphics/CGContext/compile_CGContext_setShadow_offset_blur`;
  this area records it with `CoreGraphics/Shadows/compile_CGContext_setShadow_offset_blur`.
- `CGContext.setShadow(offset:blur:color:)`, type `(CGContext) -> (CGSize, CGFloat, CGColor?) -> Void`.
  The entry names `CoreGraphics/CGContext/compile_CGContext_setShadow_offset_blur_color`;
  this area records it with `CoreGraphics/Shadows/compile_CGContext_setShadow_offset_blur_color`.

Neither page shows a default argument. The pages give no version for tvOS, and the CGContext
entries omit tvOS availability.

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

These are questions the documentation leaves unspecified. All use blur 0; see the observations below.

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
  the global alpha before the shadow, compared with the fourth (after it), to tell whether the order counts.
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

Questions answered by the measurements below:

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

## Oracle observations: zero blur

All numbers here are stored premultiplied RGBA bytes, recovered by rounding each normalized
sample times 255. K at full object opacity is [0,31,153,153], O is [255,102,0,255], and empty
pixels are [0,0,0,0]. The observations apply to the tested bitmap format and samples.

- **U1** (`u1_initial`, `u1_plain`, `u1_plain_ground`): initially the shadow sample is empty.
  The plain overload gives [0,0,0,85] on transparent and [136,102,34,255] over G, confirming D3.
- **U2** (`u2_left_down`, `u2_left_up`, `u2_right_down`, `u2_right_up`): only the corresponding
  candidate center has K; the other three are empty. Positive y points up, positive x right (D6).
- **U3–U4** (`u3_colored_*`, `u3_plain_*`, `u4_colored_*`, `u4_plain_*`): both overloads place
  the shadow in device coordinates in every tested CTM. Under scale the sample (22,28) is the
  shadow and (40,46) empty; under reflection (34,50) is the shadow and (34,18) empty; under
  rotation (48,22) is the shadow and (26,36) empty. Translation gives the shadow at (44,36).
  Before scale and after undoing scale, the same device sample (22,28) is painted. Colored
  samples have K and plain samples black alpha 85. The simulator follows [color] and [Qsh]
  on base-space displacement for both overloads, contrary to a user-space reading of [plain].
- **U5–U6** (`u5_object_opaque_global_opaque`, `u5_object_half_global_opaque`,
  `u5_object_opaque_global_half`, `u5_object_half_global_half`, `u5_alpha_before`): the
  shadow-only alpha is respectively 153, 77, 77, 38, 38. At the overlap the bytes are O,
  [128,58,38,166], [128,58,38,166], [64,32,28,92], [64,32,28,92]. The object and global
  alphas both affect the shadow, and the shadow shows through the translucent object. Setting
  global alpha before or after the shadow gives identical recorded samples for H under 0.5.
- **U7** (`u7_coincident`, `u7_reference`): zero offset with zero blur still paints a shadow
  beneath H: [128,58,38,166] versus [128,51,0,128] without it.
- **U8**: the modes apply separately to shadow and object (`u8_copy` gives object alpha 128
  in the overlap and shadow alpha 77 alone; `u8_sourceIn` gives overlap alpha 39). The three
  samples in order object alone, overlap, shadow alone are as follows. In every case the
  uncovered sample is G, [204,153,51,255].

  | Golden | Object | Both | Shadow |
  |---|---|---|---|
  | `u8_normal` | 230,127,25,255 | 199,112,56,255 | 142,122,113,255 |
  | `u8_multiply` | 204,107,25,255 | 142,81,25,255 | 142,116,51,255 |
  | `u8_copy` | 128,51,0,128 | 128,51,0,128 | 0,15,77,77 |
  | `u8_clear` | 0,0,0,0 | 0,0,0,0 | 0,0,0,0 |
  | `u8_destinationOver` | 204,153,51,255 | 204,153,51,255 | 204,153,51,255 |
  | `u8_sourceIn` | 128,51,0,128 | 39,15,0,39 | 0,15,77,77 |
  | `u8_xor` | 102,76,25,127 | 109,69,18,127 | 142,107,36,178 |

- **U9** (`u9_clip_right`, `u9_clip_before`, `u9_clip_left`, `u9_outside_bitmap`): an object
  outside the clip or bitmap still casts K inside it. The left clip keeps O and removes the
  shadow sample. Setting the right clip before or after the shadow gives identical samples.
- **U10** (`u10_restore_initial`, `u10_restore_plain`, `u10_nested`, `u10_unmatched`): restore
  returns to no shadow or to the original black alpha 85, respectively. Nested restores put
  K at (10,48) after the first and (40,60) after the second, with (42,34) empty. Unmatched restore
  returns and preserves K at (42,34).
- **U11** (`u11_nil`, `u11_transparent`, `u11_plain`, `u11_nil_then_plain`,
  `u11_nil_then_colored`): nil and transparent remove the shadow sample. Plain replaces the
  color with black alpha 85 and uses the new offset; after nil either overload re-enables its
  own shadow at the new offset. The old offset sample stays empty.
- **U12** (`u12_gray`, `u12_srgb`, `u12_opaque`): gray gives [49,49,49,153], rather than
  the approximately 38 gray byte of a direct 0.25 × 0.6 product. The tested sRGB color gives
  K and opaque device RGB gives [0,51,255,255]. The additional gray measurements below
  establish four points of the conversion at alpha 0.6.
- **U13** (`u13_array_forward`, `u13_array_reverse`, `u13_separate_forward`,
  `u13_separate_reverse`): both array orders and forward separate fills give O at (34,14).
  Reverse separate fills give [102,72,153,255] there. Both array orders put all the tested
  objects above their shadows in one call.
- **U14** (`u14_hole`): K shows through the hole at (26,26) and lies beyond the fill at
  (56,26); the shadow's hole at (47,26) is empty.
- **U15** (`u15_rect`, `u15_line`, `u15_scaled_line`, `u15_crossing`): the rectangle's
  stroked shadow is K at (40,30), empty in the middle; the line has K at (42,32). The scaled
  line casts at (26,30), empty at (36,44), consistent with device offset. Crossing and single
  portions of the translucent stroke both record [0,15,77,77] in the shadow.
- **U16** (`u16_opaque`, `u16_half`): combined fill/stroke does cast a stroke shadow onto
  the fill. At (24,24) opaque gives [102,72,153,255] and half gives [89,55,104,193]. At
  (46,24) the shadow alone is [0,43,214,214] or [0,25,131,131], evidence of separate shadow
  contributions in the combined draw.
- **U17** (`u17_opaque`, `u17_enlarged`, `u17_scaled`, `u17_half_mask`, `u17_half_alpha`,
  `u17_global`, `u17_plain`): opaque and enlarged images cast K at their expected shadow
  centers. Scaled image casts K at (22,28) and nothing at (40,46). The half mask casts K
  only from the opaque half. Half-alpha image gives [128,51,0,128], [128,59,38,166],
  [0,16,77,77] at object, overlap and shadow alone. Global alpha 0.5 gives [0,15,77,77]
  at shadow alone; plain gives black alpha 85. The one-byte green differences from U5 are real.
- **U18** (`u18_clear`, `u18_zero_width`, `u18_empty_path`): clear removes both object and
  displaced shadow regions over G, leaving them empty, with G at (6,50). It therefore does
  affect the shadow region. Empty path and zero-width rectangle leave every sample empty,
  including the adjacent pixels.
- **U19** (`u19_layer`, `u19_separate`, `u19_clipped_layer`, `u19_inside_shadow`,
  `u19_restored`, `u19_alpha`, `u19_scale_inside`, `u19_scale_outside`): a layer gives O at
  (34,23) versus [102,72,153,255] in separate draws, with K at (46,24) in both. The tested
  clip preserves the layer result. An explicit inner shadow gives K at (24,48) and its outer
  shadow [0,19,92,92] at (46,48). Post-layer fill gives K at (26,50), confirming restoration.
  Alpha 0.5 before the layer gives [128,51,0,128] on the object, [128,58,38,166] at overlap
  and [0,15,77,77] at shadow alone. Both inside and outside scales give K at (22,28) and
  empty at (40,46), supporting device-space displacement also for layers.

## Oracle observations: measured blur

The full arrays in the named public goldens are the measures. The following summaries describe
them without replacing any measured point.

- **U20–U21 / M1** (`m1_blur_0`, `m1_blur_1`, `m1_blur_2`, `m1_blur_3`, `m1_blur_4`,
  `m1_blur_5`, `m1_blur_8`, `m1_blur_10`, `m1_blur_16`): all rows are mirror-symmetric
  about x = 103.5, with a maximum of 255. Their nonzero intervals are respectively 80–127,
  79–128, 78–129, 77–130, 76–131, 75–132, 72–135, 70–137, 64–143. At blur 4 the
  eight intermediate left-edge bytes are 7,24,55,101,153,199,231,248. The observed reach at
  these integer blurs equals the blur in pixels. M9 below establishes quantization of fractional
  blur at the tested values; the exact continuous kernel remains unspecified.
- **U20–U21 / M2** (`m2_impulse_2`, `m2_impulse_4`, `m2_impulse_8`): the 33×33 recorded
  grids sum to 253, 245 and 243, with centers 41, 11 and 3. At blur 2 the middle row and
  column have nonzero bytes 6,25,41,25,6. At blur 4 they differ: 1,3,7,9,11,9,7,3,1
  horizontally and 1,3,6,9,11,9,6,3,1 vertically. At blur 8 both have
  1,1,1,2,2,2,3,3,3,2,2,2,1,1,1. The quantized grids do not establish an exact
  separable or isotropic continuous kernel; at blur 4 even the axes differ by one byte.
- **M3** (`m3_corner_4`, `m3_corner_10`): the 64×64 corner arrays have maximum 255 and
  sums 146712 and 146848, respectively. They record the transition in two dimensions,
  including the corners, and do not establish an analytic corner rule.
- **U22 / M4** (`m4_scale_4_72`, `m4_scale_8_72`): both rows exactly equal their respective
  M1 rows at blur 4 and 8. `m4_scale_4_36` and `m4_scale_8_36` record the corresponding
  right-edge profiles 36 pixels to the left, truncated to the recorded range. Neither blur
  nor offset doubles under the tested CTM.
- **U23 / M5** (`m5_plain`, `m5_colored`, `m5_half`): plateau alphas are 85,153,128;
  plateau RGBA for K is [0,31,153,153]. At x = 76 M1 alpha is 7 and the three measured
  alphas are 2,4,4; at x = 79 M1 alpha 101 gives 34,61,51. These are consistent with
  scaling the filter profile by the shadow color or object alpha, to byte rounding. M10 below
  compares equal effective alphas and spatially varying masks over entire measured grids.
- **U24 / M6** (`m6_fractional_0`, `m6_fractional_4`): both rows are the corresponding
  M1 rows shifted one pixel right, including x = 80 at blur 0, which is empty. M11 below
  confirms rounding of positive and negative fractional offsets on both axes.
- **U25 / M7** (`m7_line`): the column's nonzero bytes are
  7,24,55,101,146,175,175,146,101,55,24,7; row peak is 175. Both profiles are consistent
  with the measured edge smoothing of a finite-width stroke. **M8** (`m8_image`, `m8_rect`):
  both row arrays coincide exactly, including M1's blur-4 edge bytes and peak 255. M12 below
  also confirms equality of the stroke and equivalent fill grids at four blur values.
- **U26** (`m1_blur_negative_4`, `u26_replacement`): blur -4 gives the exact blur-0 row.
  It replaces the old shadow, with K at the new offset and an empty old offset sample.
  This is an observed extension beyond the documented nonnegative range (D5).
- **U27** (`u27_nan_blur`, `u27_infinite_blur`, `u27_nan_offset`, `u27_infinite_offset`):
  all return and record O at (18,18), transparent at (42,34) and (6,50). No process ends.
  The full-grid follow-up below distinguishes the two cases: invalid blur suppresses the shadow,
  whereas invalid offset retains a previous shadow if one was set.
- **U28** (`m1_blur_64`, `m1_blur_100`, `m1_blur_500`, `m1_blur_1000`): row maxima are
  83,38,2,0; all 104 samples are 2 at blur 500 and 0 at 1000. The top-left alpha is 0,3,1,0
  respectively. The rows change at every tested blur, so they furnish no evidence of a
  fixed maximum through 1000. M13 below retains a nonzero signal at 1000 using a larger rectangle.

## Implementation

`Sources/CoreGraphics/BitmapShadow.swift` draws a shadow before its object, each composited by
the context's blend mode and clip.

- The shadow color is converted to the bitmap's color space when it is set. Its alpha is
  multiplied by the paint's and the global alpha, and the product taken to bytes; an image or a
  layer group casts by its own alpha bytes (U5, U17, U19).
- A finite blur below 0.5 reaches no pixel; any other reaches `ceil(blur)` pixels on each side
  (U20, U26, M9).
- The filter is separable. Its weights are a Gaussian with standard deviation half the reach,
  cut off at the reach, normalized to a sum of 1 and each rounded down to a multiple of 2^-14.
  The mask's bytes are filtered along x and rounded to bytes, then along y and rounded again.
  No page states this filter; it was chosen by comparison with the goldens, and it reproduces
  every byte recorded by M1–M13. The weights' lost remainders make the peak of a large shadow
  fall short of 255 (`m13_large_blur_48`: 253), and the order of the passes gives the one-byte
  difference between the axes of `m2_impulse_4`.

## Ended the process

`setShadow` with a color of positive alpha ends the process, whatever the offset and blur, in a
context that UIKit or a layer made: one of `UIGraphicsImageRenderer`, of
`UIGraphicsBeginImageContextWithOptions`, or the backing store that `CALayer.display()` hands to
`draw(in:)`. Their base space is flipped and scaled by their owner and no golden covers a shadow
there. So does `setShadow(offset:blur:color:)` with such a
color, a finite offset and a finite blur above 1000. These are limits of the implementation, not
observations of the oracle.

## Probe coverage

Both public compile goldens record `compiles: true` for the overloads named in Scope.
Public drawing probes record the questions U1–U28
and the measures M1–M13. Records use lower-left coordinates, with measure rows in increasing y
and their entries in increasing x. The image source is explicitly cleared before it is painted.

The holdout for this area samples the default and explicit shadow colors, offset direction and
transforms, the time at which an offset's space is fixed, object and global alpha, coincident
shadows, blend modes, clipping, state restoration and replacement, color spaces, arrays of
rectangles, holes, strokes, combined fill and stroke, image masks and translucency, clearing,
transparency layers, and blurred edges, impulses, corners and images. These behaviors have
public counterparts with different inputs. Additional holdout coverage includes fractional blur,
alpha multiplication, fractional displacement, stroke and rectangle grids, invalid replacement
calls and large blur profiles. Full sources are in the protected
`conformance/holdout/` tree.

## Additional measurements and oracle observations

- U12: the Apart layout with gray values 0, 0.5 and 0.75, each at alpha 0.6, supplements
  the existing gray 0.25 measurement. `u12_gray_0`, `u12_gray_0_5` and `u12_gray_0_75`
  record respectively [0,0,0,153], [88,88,88,153] and [122,122,122,153] at (42,34).
  Including `u12_gray`, the four gray bytes are 0,49,88,122. The conversion is nonlinear
  in the tested input gray; the precise transfer function is unspecified.
- U20–U23 / M9: M1's complete row for blur 0.25, 0.5, 0.75, 1.25, 1.5, 1.75, 2.5,
  3.5, 4.5, 5.5 and 8.5. A matched scaled and unscaled pair at blur 2.5 tests the
  transformation independently of integer blur values. The following table names each golden
  and the matching integer-blur M1 row or its measured nonzero interval and peak. In particular,
  1.25 already produces the blur-2 row, so ordinary nearest-integer rounding alone does not
  describe quantization. The two CTMs at blur 2.5 produce identical rows.

  | Golden | Measured row |
  |---|---|
  | `m9_fractional_blur_0_25` | equals `m1_blur_0` |
  | `m9_fractional_blur_0_5` | equals `m1_blur_1` |
  | `m9_fractional_blur_0_75` | equals `m1_blur_1` |
  | `m9_fractional_blur_1_25` | equals `m1_blur_2` |
  | `m9_fractional_blur_1_5` | equals `m1_blur_2` |
  | `m9_fractional_blur_1_75` | equals `m1_blur_2` |
  | `m9_fractional_blur_2_5` | equals `m1_blur_3` |
  | `m9_fractional_blur_3_5` | equals `m1_blur_4` |
  | `m9_fractional_blur_4_5` | equals `m1_blur_5` |
  | `m9_fractional_blur_5_5` | x 74–133, peak 255, left transition 5,13,28,49,77,110,145,178,206,227,241,250 |
  | `m9_fractional_blur_8_5` | x 71–136, peak 255, left transition 3,8,15,25,37,53,72,93,116,139,162,183,202,218,230,240,247,252 |
  | `m9_fractional_blur_scaled` | equals `m1_blur_3` |
  | `m9_fractional_blur_unscaled` | equals `m1_blur_3` |
- U20–U23 / M10: M2's full 33×33 shadow grid for an opaque impulse at blur 0.5, 2.5
  and 4.5. At blur 2.5, further impulses vary object, shadow and global alpha independently
  and together. Two adjacent pixels drawn as one image use opaque and half-alpha pixels,
  plus an all-opaque control, with independently varied shadow and global alpha. The
  grids test separability, rounding and the order of multiplication and filtering. The measured
  sums and peaks below describe the entire 33×33 grids in bytes. At 2.5 the object, shadow
  color and global alpha cases each use 0.5 in one factor and 1 in the other two. All three
  grids are exactly equal, including the one-byte horizontal/vertical difference at distance
  3 from the center (horizontal 1, vertical 2). The opaque
  impulse at 2.5 similarly has horizontal 2 and vertical 3 at distance 3. This supports equal
  treatment of the three factors for a uniform impulse at the tested alpha, while leaving
  the internal order and exact rounding of a spatially varying mask unspecified.

  | Golden | Peak | Sum |
  |---|---:|---:|
  | `m10_impulse_blur_0_5` | 158 | 254 |
  | `m10_impulse_blur_4_5` | 7 | 255 |
  | `m10_impulse_opaque` | 19 | 253 |
  | `m10_impulse_object` | 10 | 136 |
  | `m10_impulse_color` | 10 | 136 |
  | `m10_impulse_global` | 10 | 136 |
  | `m10_impulse_mixed` | 4 | 50 |
  | `m10_mask_both_opaque` | 34 | 506 |
  | `m10_mask_opaque` | 26 | 384 |
  | `m10_mask_color` | 16 | 235 |
  | `m10_mask_global` | 19 | 283 |
  | `m10_mask_mixed` | 12 | 169 |

  For the mixed-alpha image, changing shadow alpha to 0.6 or global alpha to 0.75 reduces the
  measured grid; using both gives the final row of the table. These are full measured arrays,
  so a peak or sum alone cannot substitute for the corresponding golden.
- U24 / M11: in a 96×96 bitmap, a 24×24 rectangle at (8,8) or (64,64) is displaced
  by (+28.25,+28.25), (+28.5,+28.5), (+28.75,+28.75) or their negative counterparts.
  Both blur 0 and 4 are measured at every offset. The horizontal row y=48 and vertical
  column x=48 record every coordinate 24 through 71, separating the two axes' edge rounding.
  Each row equals its corresponding column. The nonzero intervals below show the displacement
  rounds to 28 for magnitude 28.25 and to 29 for 28.5 and 28.75, in either direction on both
  axes. The blur-4 profiles extend four pixels on either side and have sum 6116, compared with
  6120 for blur 0. Each listed golden has peak 255.

  | Golden | Nonzero coordinates |
  |---|---|
  | `m11_fractional_positive_0_25_blur_0` | 36–59 |
  | `m11_fractional_positive_0_25_blur_4` | 32–63 |
  | `m11_fractional_positive_0_5_blur_0` | 37–60 |
  | `m11_fractional_positive_0_5_blur_4` | 33–64 |
  | `m11_fractional_positive_0_75_blur_0` | 37–60 |
  | `m11_fractional_positive_0_75_blur_4` | 33–64 |
  | `m11_fractional_negative_0_25_blur_0` | 36–59 |
  | `m11_fractional_negative_0_25_blur_4` | 32–63 |
  | `m11_fractional_negative_0_5_blur_0` | 35–58 |
  | `m11_fractional_negative_0_5_blur_4` | 31–62 |
  | `m11_fractional_negative_0_75_blur_0` | 35–58 |
  | `m11_fractional_negative_0_75_blur_4` | 31–62 |
- U25 / M12: M7's butt-capped horizontal stroke and a filled rectangle (8,30,32,4)
  have the same geometric bounds. Both record the complete 112×64 alpha grid at each
  of blur 0, 1.5, 4 and 8. Each pair is exactly equal over all 7168 pixels, including
  the object and shadow. The respective sums of the alpha bytes are 65280, 65280, 65172 and
  65232. This confirms the same measured outcome for the tested stroke and equivalent fill.

  | Stroke golden | Equal fill golden |
  |---|---|
  | `m12_stroke_0` | `m12_rectangle_0` |
  | `m12_stroke_1_5` | `m12_rectangle_1_5` |
  | `m12_stroke_4` | `m12_rectangle_4` |
  | `m12_stroke_8` | `m12_rectangle_8` |
- U27: establish a black shadow at (24,16), then call the colored method with a distinct
  color and offset (16,24). In separate probes substitute NaN, positive infinity or negative
  infinity for blur, x or y. Record every premultiplied RGBA pixel of the 64×64 bitmap
  after filling the Apart rectangle, which distinguishes retention, removal and displacement.
  `u27_prior_nan_blur`, `u27_prior_infinite_blur` and `u27_prior_negative_infinite_blur`
  contain just the 12×12 opaque object and transparent pixels elsewhere. In contrast,
  `u27_prior_nan_x`, `u27_prior_nan_y`, `u27_prior_infinite_x`, `u27_prior_infinite_y`,
  `u27_prior_negative_infinite_x`, `u27_prior_negative_infinite_y` all contain the object and
  the earlier opaque black 12×12 shadow at (36,28), with all other pixels transparent.
  Thus at these invalid values the colored call suppresses the shadow for invalid blur,
  and preserves the earlier black color and offset for invalid displacement. All nine return.
- U28 / M13: a 256×384 opaque rectangle at (32,64) in a 1024×512 bitmap, offset (400,0).
  Measure blur 48, 64, 72, 80, 96, 100, 112, 128, 160, 192, 256, 500 and 1000. Record
  alpha at every x from 288 to 1023 on row y=256 and every y in column x=560. The larger
  rectangle keeps a stronger signal when the previous small rectangle quantizes to zero.
  The row and column peak agree at every measured blur. The full profiles continue changing
  through 1000, including between 500 and 1000. The nonzero 1000 result demonstrates that a
  zero row at that blur on the small object is compatible with quantization rather than a cap.

  | Golden | Row and column peak | Row sum | Column sum |
  |---|---:|---:|---:|
  | `m13_large_blur_48` | 253 | 64838 | 97174 |
  | `m13_large_blur_64` | 253 | 64784 | 97152 |
  | `m13_large_blur_72` | 253 | 64764 | 97114 |
  | `m13_large_blur_80` | 253 | 64684 | 96982 |
  | `m13_large_blur_96` | 251 | 64496 | 95990 |
  | `m13_large_blur_100` | 253 | 64636 | 96460 |
  | `m13_large_blur_112` | 251 | 64342 | 95394 |
  | `m13_large_blur_128` | 250 | 64120 | 94196 |
  | `m13_large_blur_160` | 234 | 64007 | 86458 |
  | `m13_large_blur_192` | 213 | 63518 | 77200 |
  | `m13_large_blur_256` | 161 | 56449 | 60740 |
  | `m13_large_blur_500` | 59 | 30985 | 26316 |
  | `m13_large_blur_1000` | 16 | 10367 | 7708 |

## Not probed

Each is "Unspecified: confirm with a probe"; the inputs named would settle it.

- The precise gray transfer function (U12): the four measured gray values establish samples,
  with other values and alpha combinations outside the measure.
- Boundaries of blur quantization (U20): M9 establishes the tested profiles, with unmeasured
  fractional values between the tested steps still unspecified.
- The filter on a mask that is not uniform within a rectangle, such as an antialiased curve at
  a large blur, for the order and rounding of the two passes (U20–U23): an ellipse filled in
  M13's bitmap at blurs 16 and 128, with the whole shadow's alpha recorded on several rows.
- Other fractional offset magnitudes and fractions closer to integer or half-integer boundaries
  (U24): M11 establishes the tested offsets on both axes.
- The behavior beyond blur 1000 (U28): M13 measures up to 1000; larger blur values and a
  correspondingly larger rectangle would test a maximum beyond that range.
- The reach of a blur between 0.25 and 0.5 and between the other steps of M9: M1 with 0.3, 0.4,
  1.1, 2.1 and 6.
- A non-finite offset together with a non-finite blur, with `nil` or with no earlier shadow, and
  non-finite values given to the plain method: the layout of U27 for each. The implementation
  takes `nil` first, then keeps the earlier shadow for the offset.
- A layer whose content lies outside the bitmap or clip, or whose rectangle is smaller than the
  shadow's displacement: U19 with such content and rectangle. The implementation casts from what
  the layer's bitmap holds and clips the shadow by the context's clip.
- The shadow of a tiled image: `u17_opaque` drawn with `byTiling: true` under a clip. The
  implementation casts from the unclipped tiling.
- Shadows in a context of `UIGraphicsImageRenderer`, of
  `UIGraphicsBeginImageContextWithOptions` or of a layer's `draw(in:)`: U2 and M1 in each at
  scales 1 and 2.

- Shadows of text, gradients, shadings and patterns: Apart with each of them clipped to the object's rectangle, and
  whether the clip then hides the shadow.
- Shadows with `setShouldAntialias(false)`: M1 with blur 0 and the offset of M6, with the setting on and off.
- Other pixel formats: U5 in a gray and a `noneSkipLast` context.
- `setShadow` with a pattern color or one in CMYK or a wide-gamut space: Apart with such a color.
- Blur at the edge of the clip and of the bitmap: M3 with a clip through the blurred zone, against
  M3 without one, for whether the filter sees what the clip hides.
