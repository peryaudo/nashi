<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Patterns

Spec memo for `CGPattern`, its callbacks and tiling modes, and the members of `CGContext`,
`CGColorSpace` and `CGColor` that paint with one (PROMPT.md §7.6 step 2, a baseline area: nothing
under `Sources/`). Documentation statements are own-words summaries of the cited pages. The oracle has
not run for this area: no golden exists, and everything under "Open points" is unanswered.

## Sources

Fetched 2026-12-19 from developer.apple.com, at most one page per second (for the reference pages,
their DocC data under `https://developer.apple.com/tutorials/data/documentation/...`). `F` stands for
`https://developer.apple.com/documentation/coregraphics`.

| Tag | Page |
|---|---|
| [P] | F/cgpattern |
| [init] | F/cgpattern/init(info:bounds:matrix:xstep:ystep:tiling:iscolored:callbacks:) |
| [tid] | F/cgpattern/typeid |
| [T] | F/cgpatterntiling, F/cgpatterntiling/init(rawvalue:) (declarations only) |
| [nd] | F/cgpatterntiling/nodistortion |
| [md] | F/cgpatterntiling/constantspacingminimaldistortion |
| [cs] | F/cgpatterntiling/constantspacing |
| [cb] | F/cgpatterncallbacks, with the pages of `version`, `drawPattern`, `releaseInfo`, `init()` and `init(version:drawPattern:releaseInfo:)` (the initializers: declarations only) |
| [draw] | F/cgpatterndrawpatterncallback |
| [rel] | F/cgpatternreleaseinfocallback |
| [fp] | F/cgcontext/setfillpattern(_:colorcomponents:) |
| [sp] | F/cgcontext/setstrokepattern(_:colorcomponents:) |
| [phase] | F/cgcontext/setpatternphase(_:) |
| [fcs] | F/cgcontext/setfillcolorspace(_:) |
| [scs] | F/cgcontext/setstrokecolorspace(_:) |
| [space] | F/cgcolorspace/init(patternbasespace:) |
| [color] | F/cgcolor/init(patternspace:pattern:components:) |
| [cpat] | F/cgcolor/pattern |
| [Qpat] | https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d/dq_patterns/dq_patterns.html (the archived Quartz 2D Programming Guide, chapter on patterns) |

What this memo says of bitmap contexts, the CTM, clips and the graphics state comes from
[BitmapContext.md](BitmapContext.md), of strokes from [Stroke.md](Stroke.md), of transparency layers
from [BlendModes.md](BlendModes.md), and of colors from [CGColor.md](CGColor.md), with their goldens.

## Scope

The 34 entries of `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/Patterns"`: `CGPattern`,
`CGPatternTiling` and `CGPatternCallbacks` with all the members their pages list, the two callback
type aliases, five methods of `CGContext` (`setFillPattern`, `setStrokePattern`, `setPatternPhase`,
`setFillColorSpace`, `setStrokeColorSpace`), `CGColorSpace.init(patternBaseSpace:)`,
`CGColor.init(patternSpace:pattern:components:)` and `CGColor.pattern`.

- The two color-space setters and the pattern color space are here because [fp] and [sp] require a
  pattern space to be current. The entries replace what `docs/known-gaps.md` says of the two members
  of `CGColor`, and what it says of the pattern initializer of `CGColorSpace`.
- `CGColorSpace.baseColorSpace` belongs to `CoreGraphics/ColorSpaces`.
- The component-pointer overloads of `setFillColor(_:)` and `setStrokeColor(_:)`, which [fcs] and
  [scs] refer to, have no entry.
- The C functions `CGPatternRetain` and `CGPatternRelease`, listed by [P], have no entry, as in the
  other areas, nor has `SendableMetatype`, listed by [T].
- `rawValue` of the tiling has no link on [T]. Its entry cites the page of the `RawRepresentable`
  requirement, https://developer.apple.com/documentation/swift/rawrepresentable/rawvalue-swift.property,
  with the type that [T] gives for `init(rawValue:)`.
- Pixels on the edge of a cell, of a mark or of the painted shape are not recorded.
- Contexts made by UIKit, where [Qpat] says the pattern space is flipped too, belong to the areas of
  UIKit drawing.
- Availability is what each page states. [P], [T], [cb], [draw], [rel] and their members without a
  version have none; tvOS is left out where its version is missing.

**Names.** Both callback pages write plain Swift function types, and the structure's fields are optional
of them. The archived guide shows C function pointers. Probes pass closures that capture nothing, and reach
their data through `info` (U3). Components and callbacks are passed as pointers (`&callbacks`, an array).

**Compile probes.** Each entry names its probe in `compileProbe`; the conformances of a type share the
probe `compile_conformances_<Type>`.

## Documented behavior

The pattern
- D1. A pattern is a cell that a callback draws, and the context repeats it over what is painted.
  It is used like a color: set it, then call any function that fills or strokes. [P] [Qpat]
- D2. `bounds` is the cell's box in pattern space, and what the callback draws is clipped to it. [init]
- D3. `xStep` and `yStep` are the distances from the start of one cell to that of the next, in
  pattern space. Steps equal to the size of the bounds make cells abut; larger steps leave gaps;
  smaller ones make cells overlap. [init] [Qpat]
- D4. `matrix` maps pattern space to the default user space of the context. [init] That is the base
  space, whatever the CTM is at the time. [Qpat]
- D5. Conceptually each cell is drawn so: save the state, move to the cell's origin, concatenate the
  pattern matrix, clip to the bounds, call the callback, restore. [Qpat]
- D6. The callback must draw the same each time, and the graphics state of the context that uses the
  pattern does not influence the cell. [init] [draw]
- D7. The callback gets the `info` pointer given at creation, and a context. [draw]
- D8. `version` is 0. `releaseInfo`, which may be nil, is called with `info` when the pattern is freed.
  [cb] [rel] [Qpat]
- D9. The initializer is failable; the page does not say when it gives `nil`. [init]

Tiling
- D10. `noDistortion` keeps the cell as it is and lets the distance between cells vary by up to one
  device pixel. [nd] [Qpat]
- D11. `constantSpacingMinimalDistortion` keeps the distance and may distort the cell by up to one
  device pixel. [md] [Qpat]
- D12. `constantSpacing` keeps the distance and may distort the cell further for speed. [cs] [Qpat]

Colored and uncolored
- D13. A colored pattern (`isColored` true) sets its own colors in the callback. Its color space is a
  pattern space without a base, and the components are one number, an alpha for the whole pattern.
  [init] [fp] [sp] [space] [Qpat]
- D14. An uncolored pattern (stencil, mask) takes its color when it is set. Its color space is a pattern space
  over the base space that gives the components their meaning: the components of that space, then
  alpha. [fp] [sp] [space] [Qpat] One pattern can be painted in different colors. [Qpat]
- D15. The callback of an uncolored pattern must not set a color or a color space; the result is
  undefined if it does. [draw]

Setting it
- D16. The current fill space must be a pattern space for `setFillPattern`, the stroke space
  for `setStrokePattern`; otherwise the result is undefined. [fp] [sp]
- D17. Setting a color space gives the color an initial value that suits the space. [fcs] [scs]
- D18. The phase is a translation applied before the pattern is drawn, as if the pattern matrix were
  changed. It is part of the graphics state, and (0, 0) by default. A phase of (2, 3) starts the
  tiling at (2, 3) of the default user space. [phase] The same page calls the phase a value in user space,
  which differs from this under a CTM other than the identity (U23).
- D19. The context retains the pattern and the color space. [fp] [sp] [fcs] [scs]
- D20. A color made from a pattern space, a pattern and components holds the pattern, and
  `CGColor.pattern` returns it. Components out of range are said to be clamped. [color] [cpat]

## How to record

The setup is that of BitmapContext.md, "How the probes record": 64×64 pixels, 8 bits per component,
device RGB, `premultipliedLast`, the stored premultiplied bytes divided by 255, kind `.sample`
(tolerance 2/255 per component). One pattern drawing per context unless a point needs two. Points are in base space
with y up and name a pixel center: (x + 0.5, y + 0.5) is column x, row 63 - y (BitmapContext.md, U1).

- **Standard cell.** Bounds (0, 0, 16, 16), steps 16, identity matrix, `constantSpacing`. Colored, it
  fills three quarters of the cell and leaves the fourth: lower left A = (0.9, 0.2, 0.1), lower right
  B = (0.1, 0.7, 0.3), upper left C = (0.2, 0.3, 0.9), upper right clear, all opaque. Uncolored, it
  fills the lower left quarter only, without setting a color. The whole bitmap is filled.
- Sample at least the centers of all four quarters, (4.5, 4.5), (12.5, 4.5), (4.5, 12.5) and
  (12.5, 12.5), in the first cell and in two others that are neighbors neither of it nor of
  each other in x or y.
- Every sampled center keeps at least 1.5 pixels from the edge of a mark, of a cell and of the shape,
  after all transformations. Where distortion is allowed (D10 to D12) and the geometry is not whole
  pixels, keep 2.
- The callback must not depend on how often it is called. What it sees goes to storage behind `info`, and a
  probe records that it was called at all, not the number of calls.
- Keep the pattern, the storage behind `info` and the context alive until the pixels are read, except
  in U6. Bound the cost: at most about 100 cells in a drawing.
- A point that may end the process has a probe of its own, so that it takes no other answer with it.

## Open points

Each is "Unspecified: confirm with a probe". The candidate answers are listed where they are not plain.

### Creating

- U1. Raw values of the three tilings, and whether `init(rawValue:)` accepts 3, -1 and `Int32.max` (nil, or
  a value that keeps the number).
- U2. `CGPatternCallbacks()`: its version, and whether both fields are nil. Reading back the fields of the
  other initializer: version 7, and whether each callback is nil, with one callback given and the other nil.
- U3. Whether a closure that captures a local variable is accepted as `drawPattern` and as `releaseInfo`:
  one compile diagnostic each (an error if the types are C function pointers).
- U4. For which arguments the initializer returns nil, one probe each, otherwise the standard cell:
  `drawPattern` nil; version 1; bounds of width 0, of height 0, `.null`; bounds (16, 16, -16, -16);
  `xStep` 0; `yStep` 0; a singular matrix (a = 0, d = 1). Where a pattern results, fill with it and
  sample. For zero steps the candidates are no paint, a single cell, and a step replaced by the size of the bounds.
- U5. Negative steps -24 with the standard bounds: the lattice of 24, or no paint, or nil.
- U6. `releaseInfo`: whether it is called exactly once with the `info` given; that it is not called while a
  context still holds the pattern as its fill, after the caller's last reference is gone; and that it has
  been called once the context replaced the pattern by a solid color, or was itself freed.
  Create and drop the references inside an autorelease pool.
- U7. `typeID` against `CFGetTypeID` of a pattern and of a `CGColor`. Equality and hashes of a pattern
  with itself and with a second one made from the same arguments.

### The cell and the lattice

- U8. The standard cell on the whole bitmap: that the lattice starts at the origin of base space, continues
  to all sides, and leaves the clear quarter clear. The same for a fill of (20, 20, 40, 40), to tell a
  lattice fixed in base space from one that starts at the painted shape.
- U9. Bounds with another origin: bounds (8, 0, 16, 16), steps 16, with marks at x 8 to 16 in A and 16 to 24 in B.
  The cell appears at its own coordinates (A at x = 12.5), or the lower-left corner of the bounds moves to the origin
  (A at 4.5, B at 12.5). Also bounds (-8, -8, 16, 16) with the quarters drawn around the origin.
- U10. The clip to the bounds: steps 32, bounds (0, 0, 16, 16), a callback that fills (-32, -32, 96, 96).
  Sample (8.5, 8.5), (24.5, 8.5), (8.5, 24.5), (24.5, 24.5).
- U11. Larger and unequal steps: `xStep` 24, `yStep` 20 with the standard bounds, sampled in the cells
  (0, 0), (1, 1) and (2, 2) and in the gaps between.
- U12. Which cell is on top where they overlap: bounds (0, 0, 16, 16), `xStep` 12, `yStep` 16, opaque strips A at
  x 0 to 4 and B at 12 to 16. At (14.5, 8.5) and (26.5, 8.5) A means that the cell further right
  is drawn later. The same vertically, with `yStep` 12, at (8.5, 14.5) and (8.5, 26.5).
- U13. Bounds larger than the bitmap, (0, 0, 100, 100) with steps 100 and four quarters of 50: one cell, sampled on
  both sides of x = 50 and y = 50.

### Fractional steps and the tiling modes

In a context of 240×24 with each of the three tilings. Marks are 5 to 5.2 pixels wide.

- U14. Bounds (0, 0, 10.4, 24), `xStep` 10.4, `yStep` 24, a mark at x 0 to 5. Fill the entire
  bitmap. For n = 0 to 20, sample the pixels containing x = 10.4n + 2.6 and 10.4n + 7.8
  with `noDistortion`, and the centers x = 11n + 2.5 and 11n + 8.5 with the two constant-spacing
  modes, at y = 12.5. For the constant-spacing modes also sample x = 106.5 and 112.5, where
  the ideal and 11-pixel lattices predict opposite interior values.
- U15. The same device geometry from a matrix: bounds (0, 0, 8, 24), steps 8 and 24, matrix scale
  (1.3, 1), a mark at x 0 to 4. Use the same sample positions as U14.
- U16. The same as U14 along y, in a context of 24×240.

  Prior oracle observations (`fractional_x_*`, `fractional_y_*`, `fractional_matrix_*` public
  goldens, before the sampling repair): the no-distortion mode painted the ideal mark samples and
  left the gap samples clear in the painted region. Both constant-spacing modes had mark/gap
  inversions by cell 7 and fractional alpha at intervening samples. The observations are consistent
  with an 11-device-pixel repeat in both directions and for the scaled matrix, rather than 10.4.
  The previous fill stopped at coordinate 128, so the repeat beyond that point is unverified.
  The revised marks start at the leading cell edge to leave interior gap samples away from both
  cell and mark boundaries. The revised oracle run must confirm the inferred repeat over the full
  bitmap and the discriminating samples.

- U17. The standard cell at whole pixels with each of the three tilings: whether all samples agree.

### The pattern matrix

- U18. On the standard cell, one probe each: scale (2, 2), scale (1.5, 0.75), translation (8, 0), translation (0, 8),
  scale (-1, 1), rotation by a quarter turn counterclockwise, rotation by 0.5 radians, shear
  (a, b, c, d) = (1, 0, 0.5, 1). For each, map the sample back by the inverse matrix to find the expected quarter.
  For the quarter turn, (4.5, 12.5) is clear if the matrix maps pattern space to base space, A if its
  inverse does, and C if it has no effect. Under shear and turn the lattice must follow the matrix too, so
  sample cells away from the origin.
- U19. Whether bounds and steps are scaled with the cell's content: scale (2, 2) with steps 24, sampled in the
  second cell, which starts at 48 if the steps are scaled and at 24 if not.

### The CTM

- U20. D4 for the standard cell, one probe each with the CTM changed by translation (8, 0), scale (2, 2) and a
  quarter turn, while the filled shape covers the bitmap. At (4.5, 12.5) the fixed lattice gives C; one that follows
  the translation is clear there; one that follows the scale gives A.
- U21. The time that counts: the CTM translated by (8, 0) before the color space and the pattern are set and restored to the
  identity before the fill, and the reverse. A lattice tied to the CTM at either time would
  tell the two apart.
- U22. A singular CTM, scale (0, 1), after which the fill covers nothing (BitmapContext.md, U21):
  that all samples stay clear and the next fill after a restore still shows the pattern.

### The phase

With the standard cell, a shift along x by s pixels gives these colors at (4.5, 4.5) and (12.5, 4.5):
s = 0: A, B; s = 8: B, A. Where s can also be 4 or 16, the points named tell the shifts apart.

- U23. The space of the phase. (a) Phase (8, 0) and (0, 8), identity CTM: the basic shift and its sign;
  phase (4, 0) at (2.5, 4.5) and (6.5, 4.5) is B, A for a shift to the right and A, B for one to the
  left. (b) Phase (4, 0) set and used under CTM scale 2, the same two points: B, A if the phase is in base
  space, B, B if in user space. (c) Phase (8, 0) with pattern matrix scale 2 at (4.5, 12.5) and
  (12.5, 12.5): B, A if base space, B, B if pattern space, A, A if without effect. (d) Phase (8, 0) with the
  pattern matrix turned by a quarter counterclockwise at (4.5, 12.5): B if base space, C if pattern
  space, clear if without effect.
- U24. If the phase follows the CTM, at which time: phase (4, 0) set under scale 2 and used under the
  identity, and the reverse, at the points of (b).
- U25. Phases beyond a step and below zero: (24, 0) against (8, 0), (-4, 0) against (12, 0), (3, 5) against (19, 37).
- U26. That the phase is in the graphics state: set (8, 0), save, set (0, 8), restore, fill. That it is replaced, not
  added to, by a second call. That it acts on a pattern set before the phase and on one set after.
- U27. That one phase serves both fill and stroke.

### Color

- U28. Colored pattern with alpha components 1, 0.5 and 0, at all four quarters.
- U29. Whether that alpha acts on the cell as a whole: a callback that fills the cell with opaque A and then
  its left half with opaque B, alpha 0.5. The left half has alpha 0.5 if as a whole, 0.75 if each
  operation is weakened.
- U30. Whether it acts on the overlap of cells: the geometry of U12 (`xStep` 12) with opaque full cells of A,
  alpha 0.5, at (14.5, 8.5): alpha 0.5 or 0.75. The same for an uncolored pattern with color alpha 0.5.
- U31. Uncolored pattern over device RGB, sRGB and device gray base spaces: components (0.2, 0.6, 0.8, 1) and
  (0.3, 1), then alpha 0.5. One pattern filled into the two halves of the bitmap in two colors.
- U32. Partial coverage in an uncolored cell: a callback that calls `setAlpha(0.5)` and fills, painted with color alpha 0.5
  (alpha 0.25, or 0.5 if the cell is only a shape).
- U33. Components out of range: an alpha of 1.5 and of -0.5 for a colored pattern, (1.5, -0.5, 0.5, 1) for an
  uncolored one, through the context and through `CGColor`.
- U34. The global alpha: `setAlpha(0.5)` on the context with component alpha 0.5 (0.25 if they multiply),
  colored and uncolored.
- U35. The blend mode of the context: the standard cell with `copy` over an opaque ground. The clear
  quarter becomes clear, or keeps the ground. The same with `multiply` (BlendModes.md gives the mode
  for solid sources) and with `normal` for a cell of alpha 0.5.
- U36. A context in device gray and a colored cell: the samples against solid fills of the same colors.

### The state inside the callback

- U37. D6, one probe each. Before painting the context has: fill color B (paint the pattern through the stroke so B remains current); `setAlpha(0.5)`; a line width of 6; a
  clip; blend mode `copy`. The callback of a colored pattern draws without setting the attribute in question. Record whether
  its default fill is opaque black, and whether the other attributes are those of a new context. For alpha, tell
  an inherited value from the effect of U34 by sampling one quarter drawn after the callback itself called `setAlpha(1)`.
- U38. What the callback changes and does not restore (CTM translation, clip, fill color, an unfinished path) is not
  seen by the next cell or by the context afterwards: stroke with a pattern while a solid fill is current.
  Each cell draws its first mark before setting a color and leaves a rectangular path. Sample three
  cells, record the context's `ctm` and `isPathEmpty`, and fill a separate region with the current
  solid fill without resetting it or restoring graphics state.
- U39. `info` in the callback is the pointer given; with nil it is nil. The callback has been called
  after a fill that covers pixels. Whether it is called for a fill with an empty rectangle is recorded separately.
- U40. An uncolored callback that sets a fill color all the same (D15): the given color, the callback's color, or neither.
  One probe, marked as documented to be undefined.
- U41. A colored callback that fills with another pattern, whose cell is 8 wide: whether the inner lattice starts
  at each outer cell or at the base origin. Use outer steps of 20, so that the two disagree.

### Setting, replacing, keeping

- U42. Mismatches, one probe each, all documented or implied to be undefined: `setFillPattern` with the default
  fill space; a colored pattern with a space over device RGB and components (0.5, 1, 1, 1); an uncolored pattern with a space
  without a base and component 0.5. Give at least five numbers in every array, so that no more are read
  than exist.
- U43. `setFillColorSpace` and `setStrokeColorSpace` with device RGB, device gray and sRGB after an opaque red: the
  initial color. With a pattern space and no pattern set: what a fill paints.
- U44. Whether `setFillPattern` keeps working after `setFillColorSpace` is called again with the same space
  (the initial value of D17, or the pattern still).
- U45. `setFillColor(red:green:blue:alpha:)` after a pattern paints solid; a pattern set again needs the space again
  (the space having been changed by the color call). Record the second as a case of U42 in a probe of its own.
- U46. Save and restore bring back pattern, space and components, for fill and for stroke.
- U47. The pointer of the components is read at the call: change the array afterwards, then fill.

### Painting operations

- U48. Every way to fill shows the same lattice at the same points: `fill(_:)` with a rectangle and with an array,
  `fillEllipse(in:)`, `fillPath(using:)` with both rules on nested rectangles (the hole stays clear),
  `drawPath(using: .fill)`. Overlapping rectangles in one array paint once.
- U49. Clips (two disjoint rectangles, an ellipse) restrict the pattern and do not move it.
- U50. Strokes of width 24: a horizontal and a slanted line, a rectangle and an ellipse, with a colored and an
  uncolored pattern. The lattice is that of the fill, fixed in base space, or follows the path. Also
  `stroke(_:width:)` and `strokeLineSegments(between:)`.
- U51. A stroke narrower than the cell, of width 4 along y = 4 across the bitmap: only the part of the cells
  inside the outline is painted. Sample on the line (y = 4.5) in A and in B, and beside it at y = 12.5.
- U52. A dashed stroke: gaps clear, dashes with the pattern.
- U53. `drawPath(using: .fillStroke)` with a pattern for the fill and another for the stroke, with a pattern and a solid
  color, and with the two exchanged: that the two settings are independent.
- U54. Stroking under CTM scale (2, 1): the outline is scaled, the pattern is not.
- U55. A fill inside a transparency layer, bounded by (8, 8, 48, 48) and unbounded: the lattice starts at
  the base origin, or at the corner of the layer. Layer rectangle and step must not be multiples: use the step 20 of U11.

### The color object

- U56. `CGColorSpace(patternBaseSpace:)` with nil, device RGB, device gray and a pattern space: nil or not, and
  `model`, `numberOfComponents` and `name` of each result.
- U57. `CGColor(patternSpace:pattern:components:)`, colored and uncolored: nil or not, `pattern` identical to the one
  given, `numberOfComponents`, `components`, `alpha`, `colorSpace`. `pattern` of an RGB color is nil.
  The same initializer with device RGB as the space, and with the mismatches of U42.
- U58. `setFillColor(_:)` and `setStrokeColor(_:)` with such a color paint what the two calls of D16
  paint, without a space set first.
- U59. `copy(alpha: 0.5)` of such a color: `pattern`, `alpha`, and the samples. Equality of two colors made from the same
  space, pattern and components, and of two with different patterns.

## Not probed

Nothing has been observed yet. Beyond the open points, these are left out on purpose; the inputs named
would settle them.

- What the three tilings do within their one pixel: whole rows of U14 and U15, in which the width of each mark and gap
  is counted, for steps of 10.25, 10.5 and 10.75.
- The antialiased edges of cells and marks, and seams between abutting cells under rotation or
  fractional scale: whole bitmaps as in `CoreGraphics/EdgeCoverage`.
- How often the callback is called, and with a context of what size, scale and class: an implementation detail that
  D6 forbids to matter; a counter and the context's properties for cells of 8, 64 and 512 units would show it.
- NaN and infinite bounds, matrices, steps, phases and components: one probe per argument.
- Very small steps (0.01 and below on a whole bitmap), whose cost is not bounded by the probe.
- An array of components shorter than the space asks for: it reads memory the caller does not own.
- CMYK, Lab, extended and wide-gamut base spaces: U31 in each, after `CoreGraphics/ColorSpaces`.
- Text, images used as masks, and shadows painted with or over a pattern: they belong to areas that come later.
- Drawing with one pattern from several threads.

No answer of this area is a table over a domain that must be recorded whole; the raw values of U1 are
complete with the three cases and the three unnamed numbers.

## Probe coverage before oracle

The compile probes exercise the declarations and conformances in the API inventory. Public
behavior probes cover U1–U2 and U4–U59, including isolated inputs for the potentially invalid
initializers and color-space combinations. U3 needs compiler rejection measurements for capturing
closures. The compile probes currently verify capture-free closures against both callback types.
No compiler rejection has been observed yet.

The holdout samples the public behaviors of cell geometry and clipping, unequal and overlapping
steps, integral and fractional tiling, matrix and CTM mappings, phase and graphics-state restore,
colored alpha and stencil color, blend modes, setting and replacing colors, rectangle and path
painting, clipping, strokes, and pattern color objects, with different colors and sample locations.
The oracle has yet to validate the probes and produce their goldens.
