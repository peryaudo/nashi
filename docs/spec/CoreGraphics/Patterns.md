<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Patterns

Spec memo for `CGPattern`, its callbacks and tiling modes, and the members of `CGContext`,
`CGColorSpace` and `CGColor` that paint with one (PROMPT.md §7.6 step 2; implemented in
`Sources/CoreGraphics/Pattern.swift`). Documentation statements are own-words summaries of the cited pages. The public oracle goldens are recorded below.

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

The 31 entries of `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/Patterns"`: `CGPattern`,
`CGPatternTiling` and `CGPatternCallbacks` with all the members their pages list, the two callback
type aliases, the `==` and `hash(into:)` of `CGPattern`, `CGColorSpace.init(patternBaseSpace:)`,
`CGColor.init(patternSpace:pattern:components:)` and `CGColor.pattern`.

This area also specifies the behavior of five methods of `CGContext` (`setFillPattern`,
`setStrokePattern`, `setPatternPhase`, `setFillColorSpace`, `setStrokeColorSpace`). Their API entries
and the compile probes named by those entries belong to `CoreGraphics/CGContext`.

- The two color-space setters and the pattern color space are here because [fp] and [sp] require a
  pattern space to be current. The two `CGColor` pattern members have API inventory entries.
- `CGColorSpace.baseColorSpace` belongs to `CoreGraphics/ColorSpaces`.
- The component-pointer overloads of `setFillColor(_:)` and `setStrokeColor(_:)`, which [fcs] and
  [scs] refer to, have entries in `CoreGraphics/CGContext` and are outside the behavior covered here.
- The C functions `CGPatternRetain` and `CGPatternRelease`, listed by [P], have no entry, as in the
  other areas, nor has `SendableMetatype`, listed by [T].
- `rawValue` of the tiling has no link on [T]. Its entry cites the page of the `RawRepresentable`
  requirement, https://developer.apple.com/documentation/swift/rawrepresentable/rawvalue-swift.property,
  with the type that [T] gives for `init(rawValue:)`.
- Color samples are taken away from cell, mark and shape edges. U14–U16 also measure
  alpha coverage along complete rows or columns to determine the fractional repeat geometry.
- Contexts made by UIKit, where [Qpat] says the pattern space is flipped too, belong to the areas of
  UIKit drawing.
- Availability is what each page states. [P], [T], [cb], [draw], [rel] and their members without a
  version have none; tvOS is left out where its version is missing.

**Names.** Both callback pages write plain Swift function types, and the structure's fields are optional
of them. The archived guide shows C function pointers. Probes pass closures that capture nothing, and reach
their data through `info`. The U3 oracle compiler diagnostics establish that both aliases
are C-convention function pointers, as now recorded in the API inventory.
Components and callbacks are passed as pointers (`&callbacks`, an array).

**Compile probes.** Each of the 31 Patterns entries names its probe in `compileProbe`; the conformances
of a type share the probe `compile_conformances_<Type>`. The five additional `compile_CGContext_*`
probes here exercise the methods whose entries name compile probes in `CoreGraphics/CGContext`.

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
  pixels, keep 2. The fractional repeat measurements use alpha coverage only, recording every
  pixel along the center row or column to locate the actual mark boundaries.
- The callback must not depend on how often it is called. What it sees goes to storage behind `info`, and a
  probe records that it was called at all, not the number of calls.
- Keep the pattern, the storage behind `info` and the context alive until the pixels are read, except
  in U6. Bound the cost: at most about 100 cells in a drawing.
- A point that may end the process has a probe of its own, so that it takes no other answer with it.

## Oracle observations

Each U-number refers to the original recording question. Citations below are public golden
basenames under `conformance/goldens/CoreGraphics/Patterns/` (extension `.json`). The letters
A, B and C refer to the standard cell colors above; clear means all four premultiplied components
are zero. These results describe the observed inputs.

### Creating

- U1. The raw values in tiling order (D10–D12) are 0, 1, 2, all round-trip. The initializer also
  accepts 3, -1 and Int32.max and preserves the number (`tiling_raw_values`, `tiling_raw_three`,
  `tiling_raw_negative`, `tiling_raw_maximum`).
- U2. The default callbacks have version 0 and two nil fields. The memberwise initializer preserves
  version 7 and the presence of either supplied callback (`callbacks_default`, `callbacks_draw`,
  `callbacks_release`).
- U4. All the tested questionable arguments create a pattern. Nil draw, width or height zero, null
  bounds, either zero step, and a singular matrix paint only clear samples. Version 1 and bounds
  (16, 16, -16, -16) paint the standard quarters (`nil_draw`, `zero_width`, `zero_height`,
  `null_bounds`, `zero_x_step`, `zero_y_step`, `singular_matrix`, `nonzero_version`,
  `negative_bounds`). Version 1 functioning is an observed deviation from D8's version 0.
- U5. Either step -24 produces the same sampled cell and gap arrangement as its positive
  magnitude (`negative_x_step`, `negative_y_step`).
- U6. The release callback increments the counter behind the supplied pointer exactly once when
  the pattern is dropped directly (counts 1, 1), when the context replaces its fill (0, 1, 1),
  or when the retaining context is deallocated (0, 1) (`release_direct`, `release_replacement`,
  `release_context_deallocation`).
- U7. The type ID matches CFGetTypeID of the pattern and differs from that of the color.
  Self equality and self hash consistency are true; two separately created equivalent patterns
  compare unequal (`pattern_type_identity`, `pattern_equality`). Pattern color equality differs
  from this (U59).

### The cell and the lattice

- U8. The standard quarters repeat at the base-space origin, with the fourth clear; the offset
  fill rectangle restricts coverage without moving the lattice (`standard_cell`, `offset_shape`).
- U9. Nonzero bounds origin does not shift the drawing coordinates to zero. Bounds with x origin 8
  give B, A, clear, C at the standard sample points. Bounds with origin (-8, -8) give clear, C, B, A
  (`offset_bounds`, `negative_origin`).
- U10. Contrary to the clipping described by D2 and D5, a callback filling (-32, -32, 96, 96) with
  bounds (0, 0, 16, 16) and steps 32 paints A in every sampled gap as well as within cells
  (`cell_clip`).
- U11. Steps 24 and 20 give A, B, clear in each of three sampled cells/gaps (`unequal_steps`).
- U12. With step 12 and opposing opaque strips, A wins in both sampled overlaps, consistent
  with the cell further right or up being drawn later (`overlap_horizontal`, `overlap_vertical`).
- U13. A 100×100 cell with steps 100 shows A, B, C, clear across its four 50-unit quarters
  (`oversize_cell`).

### Fractional steps and the tiling modes

- U14–U16. The full 240-pixel fills now show that noDistortion gives alternating opaque A and
  clear at all 21 pairs of ideal 10.4-step samples, for x, y and matrix scale (1.3, 1) with step 8
  (`fractional_x_noDistortion`, `fractional_y_noDistortion`, `fractional_matrix_noDistortion`).
  The two constant-spacing modes agree with each other for each geometry. At centers
  10n + 2.5 and 10n + 7.5 (n = 0…20), and the additional centers 102.5 and 107.5,
  every pair is opaque A then clear, for direct x and y steps and the matrix-scaled step.
  See `fractional_x_constantSpacing`, `fractional_x_constantSpacingMinimalDistortion`,
  `fractional_y_constantSpacing`, `fractional_y_constantSpacingMinimalDistortion`,
  `fractional_matrix_constantSpacing`, `fractional_matrix_constantSpacingMinimalDistortion`.
  The six `coverage_fractional_*` public goldens resolve the repeat: each complete 240-pixel
  alpha sequence consists of 24 identical ten-pixel periods. On direct x and y steps, the period
  is [1, 1, 1, 1, 206/255, 0, 0, 0, 0, 0]; with matrix scale (1.3, 1) it is
  [1, 1, 1, 1, 1, 0, 0, 0, 0, 0]. Both constant-spacing modes have identical coverage for
  each geometry. The ten-pixel repeat for the requested device-space step of 10.4 contradicts
  D11 and D12, which say both constant-spacing modes keep the distance.
- U17. All three modes paint the same standard quarters at integral geometry
  (`whole_noDistortion`, `whole_constantSpacingMinimalDistortion`, `whole_constantSpacing`).

### The pattern matrix

- U18. The samples follow the mapping from pattern space to base space, including scale (2, 2),
  scale (1.5, 0.75), translations (8, 0) and (0, 8), mirror x, quarter turn, rotation 0.5
  radians and shear c = 0.5. The quarter-turn sample at (4.5, 12.5) is clear.
  (`matrix_scale_double`, `matrix_scale_fraction`, `matrix_translate_x`, `matrix_translate_y`,
  `matrix_mirror`, `matrix_quarter_turn`, `matrix_rotation`, `matrix_shear`).
- U19. Scale (2, 2) also scales bounds and steps: step 24 repeats at 48 in base space
  (`scaled_steps`).

### The CTM

- U20–U21. Translation, scale and quarter turn of the CTM leave the standard samples unchanged.
  Changing the translation before setting the pattern or after setting it makes no difference
  (`ctm_translate_x`, `ctm_scale_double`, `ctm_quarter_turn`, `ctm_before_setting`,
  `ctm_after_setting`).
- U22. The singular CTM produces clear samples; after restore the standard cells paint again
  (`ctm_singular_restore`).

### The phase

- U23–U24. A positive phase shifts the pattern right or up in base space. Phase (4, 0)
  gives B, A at (2.5, 4.5), (6.5, 4.5), regardless of whether scale 2 is in force when
  setting, when using, or both. A phase of (8, 0) with a pattern matrix scaled by (2, 2)
  gives B, A, B at (4.5, 12.5), (12.5, 12.5), and (30.5, 12.5).
  With a turned matrix the phase gives B at (4.5, 12.5).
  This confirms D18's default-space description and contradicts its user-space wording under
  a nonidentity CTM (`phase_x`, `phase_y`, `phase_small`, `phase_ctm_scaled`,
  `phase_set_under_scale`, `phase_use_under_scale`, `phase_matrix_scaled`, `phase_matrix_turned`).
- U25. Phases (24, 0) and (8, 0), (-4, 0) and (12, 0), (3, 5) and (19, 37)
  agree at the respective sample points (`phase_large`, `phase_x`, `phase_negative`,
  `phase_positive`, `phase_asymmetric`, `phase_wrapped`).
- U26. Restoring the graphics state brings back the previous phase, a second call replaces it,
  and the shift works whether set before or after the pattern (`phase_restored`, `phase_replaced`,
  `phase_before_pattern`, `phase_x`).
- U27. Fill and stroke both use the same phase (`phase_both_paints`).

### Color

- U28. Components 1, 0.5 and 0 for colored patterns give opaque quarters, premultiplied
  half-alpha quarters and clear samples respectively (`colored_alpha_1`, `colored_alpha_0_5`,
  `colored_alpha_0`).
- U29–U30. Component alpha 0.5 applies once over the two opaque drawing operations in
  a cell and once over the overlaps of cells, for both colored and uncolored patterns
  (alpha 128/255 throughout the overlapping marks, `alpha_inside_cell`,
  `alpha_overlapping_colored`, `alpha_overlapping_stencil`).
- U31. Device RGB and sRGB stencil components (0.2, 0.6, 0.8) paint those colors; gray 0.3
  paints equal RGB channels. Alpha 0.5 premultiplies each. Reusing the stencil with new
  components paints (0.8, 0.2, 0.3) in the other region (`stencil_rgb_opaque`,
  `stencil_rgb_half`, `stencil_srgb_opaque`, `stencil_srgb_half`, `stencil_gray_opaque`,
  `stencil_gray_half`, `stencil_recolor`).
- U32. Callback alpha 0.5 and stencil color alpha 0.5 multiply to coverage 64/255
  (`stencil_partial_coverage`).
- U33. Colored alpha 1.5 clamps to 1 and -0.5 to 0; stencil components (1.5, -0.5, 0.5, 1)
  clamp to (1, 0, 0.5, 1), both when set on the context and in a color object
  (`colored_alpha_1_5`, `colored_alpha_negative_0_5`, `stencil_outside_components`,
  `color_properties_clamp_high`, `color_properties_clamp_low`, `color_properties_clamp_stencil`).
- U34. Context alpha 0.5 multiplies component alpha 0.5 to coverage 64/255 in both kinds
  (`global_alpha_colored`, `global_alpha_stencil`).
- U35. Copy replaces even the clear quarter of an opaque ground. Multiply preserves the ground
  there and multiplies its components by the opaque marks. Normal with alpha 0.5 composites
  the marks over it, preserving the ground in the clear quarter (`blend_copy`, `blend_multiply`,
  `blend_normal`).
- U36. The device-gray pattern samples match their solid RGB fill counterparts, yielding
  123/255, 155/255 and 92/255 for A, B, C; the unpainted quarter is zero (`colored_on_gray`).

### The state inside the callback

- U37. The initial callback fill is opaque black despite the outer current fill. The outer
  alpha applies to both marks even when one resets callback alpha to 1; the outer clip
  restricts the final paint. Within the cell the two overlapping marks blend normally
  despite outer copy mode (opaque RGB approximately 0.502, 0.447, 0.2).
  However, contrary to D6, the context line width of 6 affects the callback's stroke:
  samples at y = 3.5, 4.5 and 6.5 are all opaque black in each tested cell
  (`callback_state_fill`, `callback_state_alpha`, `callback_state_clip`,
  `callback_state_blend`, `callback_state_line_width`).
- U38. The first mark remains black in each of three cells despite the callback's
  changes; the caller's CTM remains identity, its path empty and its subsequent solid
  fill gray (`callback_isolation`).
- U39. The callback receives the supplied pointer when a nonempty fill paints, and
  nil when supplied nil. The empty rectangle does not trigger the nonnil-info callback
  (`callback_info_given`, `callback_nil_info`, `callback_info_empty`).
- U40. In the documented-undefined stencil callback that sets a color, the callback's A
  paints instead of the supplied stencil color (`undefined_stencil_color`).
- U41. The nested 8-unit lattice restarts in each 20-step outer cell: corresponding
  samples are opaque A and clear in all three outer cells (`nested_cells`).

### Setting, replacing, keeping

- U42. In the documented-undefined mismatches, default fill space remains opaque black;
  colored pattern in an RGB-based pattern space paints with alpha from the first
  component (0.5); uncolored pattern without a base paints an opaque black stencil
  (`undefined_default_space`, `undefined_colored_base`, `undefined_stencil_no_base`).
- U43. Setting either fill or stroke space to device RGB, device gray or sRGB resets
  red to opaque black; setting a pattern space alone leaves the samples clear
  (`initial_fill_rgb`, `initial_fill_gray`, `initial_fill_srgb`, `initial_fill_pattern`,
  `initial_stroke_rgb`, `initial_stroke_gray`, `initial_stroke_srgb`, `initial_stroke_pattern`).
- U44. Setting the same fill pattern space again resets the pattern to clear
  (`space_reset`).
- U45. The solid red/green/blue setter replaces the pattern with RGB (0.5, 0.3, 0.2);
  setting a pattern again without the pattern space leaves that solid color
  (`solid_replaces_pattern`, `undefined_pattern_after_solid`).
- U46. Save and restore recover the fill and stroke patterns at the sampled points
  (`restore_fill_pattern`, `stroke_restored`).
- U47. Changing the components array after setting it does not change the paint
  (`components_copied`).

### Painting operations

- U48. Rectangle, rectangle array, ellipse and winding, even-odd and draw-path fills
  preserve the lattice. The even-odd hole remains clear; overlapping rectangles
  in an array have alpha 128/255 with component alpha 0.5
  (`standard_cell`, `paint_rectangle_array`, `paint_ellipse`, `paint_winding`,
  `paint_even_odd`, `paint_draw_path`).
- U49. Disjoint rectangle and ellipse clips restrict coverage while preserving
  the lattice (`clip_disjoint`, `clip_ellipse`).
- U50. The colored and stencil samples for horizontal and slanted lines, rectangles
  and ellipses agree with the base-space lattice restricted to the stroke outline;
  rectangle with explicit width and line segments also preserve it
  (`stroke_horizontal_colored`, `stroke_horizontal_stencil`, `stroke_slanted_colored`,
  `stroke_slanted_stencil`, `stroke_rectangle_colored`, `stroke_rectangle_stencil`,
  `stroke_ellipse_colored`, `stroke_ellipse_stencil`, `stroke_rectangle_width`, `stroke_segments`).
- U51. A stroke of width 4 at y = 4 paints A and B along the line and leaves the
  adjacent samples clear (`stroke_narrow`).
- U52. The dashed stroke leaves gaps clear and paints the corresponding A and B in
  the dashes (`stroke_dash`).
- U53. The fill and stroke settings are independent; each can use its own pattern
  or a solid color (`fill_stroke_two_settings`, `fill_stroke_pattern_fill`,
  `fill_stroke_pattern_stroke`).
- U54. Under CTM scale (2, 1), the stroke outline scales but the pattern remains
  in base space (`stroke_scaled_ctm`).
- U55. The bounded and unbounded transparency layers give identical base-space
  lattice samples, with step 20 and fill origin (8, 8)
  (`transparency_bounded`, `transparency_unbounded`).

### The color object

- U56. Nil, RGB and gray bases create spaces of model raw value 6, with component
  counts 0, 3 and 1 respectively. The nil-base name is kCGColorSpaceColoredPattern;
  the other names are nil. A pattern base is rejected (`pattern_space_none`,
  `pattern_space_rgb`, `pattern_space_gray`, `pattern_space_pattern`).
- U57. Colored and RGB stencil colors retain the supplied pattern and space.
  Colored components [0.5] give count 1, alpha 0.5; stencil [0.2, 0.6, 0.8, 1]
  gives count 4, alpha 1. A device RGB space (rather than a pattern space) yields
  nil. Mismatched colored-with-base and stencil-without-base each create a color
  with a different space but the same pattern; components become [0.5] and
  [0, 1], respectively. A solid RGB color's pattern is nil
  (`color_properties_colored`, `color_properties_stencil`, `color_properties_solid_space`,
  `color_properties_colored_base`, `color_properties_stencil_no_base`, `solid_color_pattern`).
- U58. Setting the color object directly supplies both pattern and space for fills
  and strokes, with the same paint at the sampled points
  (`color_object_fill_colored`, `color_object_fill_stencil`,
  `color_object_stroke_colored`, `color_object_stroke_stencil`).
- U59. Copy with alpha 0.5 retains the pattern and paints half-alpha marks for
  both kinds. Colors compare equal for both identical and separately created patterns
  even though the separately created patterns themselves compare unequal (U7)
  (`color_copy_alpha_colored`, `color_copy_alpha_stencil`, `color_equality`, `pattern_equality`).

## How Nashi paints a pattern

Inferred from the observations above; only what they show is established.

- One cell is drawn by the callback and repeated on the device lattice. The cell is one period,
  from the bounds' origin, the larger of the bounds and the step on each axis (U10, U13).
- In both constant-spacing modes the step vectors are rounded to whole pixels and the cell is
  distorted to match; the ten-pixel period and the 206/255 pixel of U14–U16 are what this gives for a
  step of 10.4. In `noDistortion` the cell keeps its size and each position is rounded.
- The lattice of one paint is composited as one group with the pattern's and the context's alpha,
  clip and blend mode (U29, U35, U37).
  The group is first multiplied by the coverage of the painted shape and of the clip, so partly
  covered pixels are antialiased as under a solid fill.
- A stencil's cell starts in the stencil color (U31, U40); the line width of the painting context
  reaches the cell (U37); a pattern set inside a cell takes the cell's space as its default space (U41).

## Not probed

The following questions remain outside the recorded answers; the inputs named would settle them.

- What the three tilings do within their one pixel for steps of 10.25, 10.5 and 10.75:
  whole rows and columns like the new U14–U16 coverage probes. The no-distortion mode's complete
  coverage series at step 10.4 is also outside the new measurements.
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

- The rounding of the steps under a rotation or shear, and the positions `noDistortion` picks:
  whole bitmaps of a turned lattice with steps of 10.4.
- A fractional lattice origin (a phase of (0.5, 0.5), a translation of 0.25): whether abutting cells
  show a seam; whole rows of alpha.
- Which callback settings besides the line width reach the cell: cap, join, dash, antialiasing.
- A pattern in a UIKit renderer context or a layer's background color: where its lattice starts.
- `baseColorSpace`, `supportsOutput` and `isWideGamutRGB` of a pattern space; a pattern space with no
  pattern under `copy`.

No answer of this area is a table over a domain that must be recorded whole; the raw values of U1 are
complete with the three cases and the three unnamed numbers.

## Probe coverage

The compile probes exercise the declarations and conformances in the API inventory. For U3 the
oracle rejected both `compile_capturing_draw_callback` (draw callback) and
`compile_capturing_release_callback` (release callback) when each closure mutated a captured
local variable. Both compiler diagnostics were: "a C function pointer cannot be formed from a
closure that captures context". The aliases in `api-docs/CoreGraphics.json` now state the C calling
convention. The two probes have been repaired in place to access the same kind of mutable integer
through the supplied `info` pointer in a capture-free closure. Both repaired probes have public
goldens recording `compiles: true`. Public behavior goldens cover U1–U2 and U4–U59, including isolated inputs for the
potentially invalid initializers and color-space combinations.

The holdout samples the public behaviors of cell geometry and clipping, unequal and overlapping
steps, integral and fractional tiling, matrix and CTM mappings, phase and graphics-state restore,
colored alpha and stencil color, blend modes, setting and replacing colors, rectangle and path
painting, clipping, strokes, and pattern color objects, with different colors and sample locations.
