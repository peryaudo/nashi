<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Stroke

Spec memo for stroking in a bitmap `CGContext` (PROMPT.md §7.6 step 2, a baseline area; stroking is
implemented on the target by `Sources/CoreGraphics/BitmapStroke.swift`). Documentation statements are own-words summaries of the cited pages.

State of this memo (2026-12-18): the public oracle goldens record U1–U43 below.
Facts cited as `CoreGraphics/BitmapContext` U*n* are oracle answers recorded in
[that memo](BitmapContext.md) with their goldens.

## Sources

Fetched 2026-12-18 from developer.apple.com (the JSON form of each reference page under
`https://developer.apple.com/tutorials/data/documentation/...`), at most one page per second.
`C` stands for `https://developer.apple.com/documentation/coregraphics/cgcontext`, `G` for
`https://developer.apple.com/documentation/coregraphics`, `Q` for
`https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d`
(the archived Quartz 2D Programming Guide).

| Tag | Page |
|---|---|
| [C] | C |
| [width] | C/setlinewidth(_:) |
| [cap] | C/setlinecap(_:), G/cglinecap, with the pages of `butt`, `round`, `square` and `init(rawValue:)` |
| [join] | C/setlinejoin(_:), G/cglinejoin, with the pages of `miter`, `round`, `bevel` and `init(rawValue:)` |
| [miter] | C/setmiterlimit(_:), G/cglinejoin/miter |
| [dash] | C/setlinedash(phase:lengths:) |
| [color] | C/setstrokecolor(_:)-1sskg, C/setstrokecolor(gray:alpha:), C/setstrokecolor(red:green:blue:alpha:) |
| [path] | C/strokepath() |
| [rect] | C/stroke(_:), C/stroke(_:width:) |
| [ell] | C/strokeellipse(in:) |
| [seg] | C/strokelinesegments(between:) |
| [draw] | C/drawpath(using:), G/cgpathdrawingmode, with the pages of its five cases and `init(rawValue:)` |
| [comp] | C/setstrokecolor(_:)-4pd8p |
| [repl] | C/replacepathwithstrokedpath() |
| [Qpath] | Q/dq_paths/dq_paths.html |
| [Qov] | Q/dq_overview/dq_overview.html |
| [Qcol] | Q/dq_color/dq_color.html |

## Scope

The 35 entries of `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/Stroke"`, which are the
enumerations `CGLineCap`, `CGLineJoin` and `CGPathDrawingMode`, whole, and the behavior of fourteen
methods of `CGContext`. The entries of those methods are in `CoreGraphics/CGContext`
([CGContext.md](CGContext.md)) and name the compile probes written here.

- `CGContext` itself, path building, filling, the fill color, `setAlpha(_:)`, the state stack, the
  CTM and the clip belong to `CoreGraphics/BitmapContext`; the probes use them without this area
  listing them. `CGColor` belongs to `CoreGraphics/CGColor`.
- Pixels on the antialiased edge of a stroke are not recorded. `CoreGraphics/EdgeCoverage` covers
  the edges of fills only.
- Not covered here, with their entries in `CoreGraphics/CGContext`:
  `setStrokeColor(_:)` taking a pointer to components [comp],
  `setStrokeColor(cyan:magenta:yellow:black:alpha:)`, `replacePathWithStrokedPath()` [repl] and
  `setFlatness(_:)`. The behavior of `setStrokeColorSpace(_:)` and
  `setStrokePattern(_:colorComponents:)` belongs to `CoreGraphics/Patterns`;
  `CGPath.copy(strokingWithWidth:lineCap:lineJoin:miterLimit:transform:)` and the dashed copy to
  `CoreGraphics/PathDerived`.
- `addCurve`, `addQuadCurve` and `addArc` belong to `CoreGraphics/CGContext`; U44 strokes what
  they add.
- `SendableMetatype`, which the enumeration pages list, has no entry.

**Two declarations named `setStrokeColor(_:)`.** The probes must pass a value of the static type
`CGColor`, so that the overload for a pointer [comp] is not chosen.

**Compile probes.** Each entry names its probe in `compileProbe`. `rawValue` has no page under the
enumerations; its entries cite the requirement of `RawRepresentable`, with the type `Int32` that the
pages of `init(rawValue:)` give. The conformances of one enumeration share
`compile_conformances_<Type>`.

Availability is what each page states. A platform for which a page gives no version is left out of
the entry; the pages of the three enumerations and of their members give none at all.

## Documented behavior

The line [width] [Qpath]
- D1. A stroke straddles the path: half the line width lies on either side.
- D2. The line width is in user-space units and is 1 by default. [width] asks for a value above 0.
- D3. Width, cap, join, miter limit, dash pattern and stroke color are part of the graphics state
  [Qov]. A value holds for every later stroke until it is set again.

Caps [cap] [Qpath]
- D4. `butt`, the default, ends the line exactly at the endpoint. `round` adds a half disc around
  the endpoint whose radius is half the width. `square` goes on past the endpoint by half the width
  and ends squarely.
- D5. The start of a subpath closed by `closePath()` is a junction and gets the join. A subpath that
  returns to its start by a line segment only has two ends there, and each gets the cap. [Qpath]

Joins [join] [miter] [Qpath]
- D6. `miter`, the default, extends the outer edges of both segments until they meet. `round` puts a
  disc of half the width as radius at the junction. `bevel` ends both segments as butt caps and
  fills the triangular notch between them [Qpath]. (The page of the case `bevel` describes a
  projection of half the width instead; see U12.)
- D7. With `miter`, when the miter length divided by the line width is greater than the miter limit,
  the junction becomes a bevel. The pages do not define the miter length; U13 records what it is.

Dashes [dash] [Qpath]
- D8. `lengths` alternates painted and unpainted lengths along the path in user-space units,
  beginning with a painted one. `phase` is how far into the pattern the line begins.
- D9. An empty array removes the pattern; strokes are solid again.

Color [color] [Qcol]
- D10. `setStrokeColor(red:green:blue:alpha:)` sets the stroke color space to DeviceRGB and the
  color; `setStrokeColor(gray:alpha:)` does the same in DeviceGray; `setStrokeColor(_:)` takes a
  `CGColor`. They are separate from the fill color.
- D11. Gray and alpha outside 0...1 are clamped. The RGB page gives the range of red, green and blue
  without saying what happens outside it.

Painting
- D12. `strokePath()` strokes the current path with the line width and stroke color of the state and
  then empties the path. [path]
- D13. `stroke(_:)` strokes the outline of a rectangle in user space; `stroke(_:width:)` does so with
  the given width, leaves the width of the state as it was, and takes every other attribute from the
  state. [rect] documents clearing the current path for both. U21 records the behavior
  of `stroke(_:)`, including the null exception. U43 records the same null exception
  for `stroke(_:width:)`.
- D14. `strokeEllipse(in:)` strokes the ellipse inscribed in the rectangle and empties the current
  path for ordinary rectangles. Null is an exception (U21). [ell]
- D15. `strokeLineSegments(between:)` begins a new path, adds one separate segment for each pair of
  points, strokes it once and leaves the current path empty. [seg] [Qpath]
- D16. `drawPath(using:)` paints the current path and empties it. `fill` and `eoFill` fill it by
  nonzero winding and by even-odd; `stroke` strokes it; `fillStroke` and `eoFillStroke` fill it under
  the respective rule first and stroke it second. [draw]
- D17. Painting happens only inside the clip [Qpath]. A translucent color is laid over what is there
  as in `CoreGraphics/BitmapContext` ("Normal blend").

## How the probes record

- As in `CoreGraphics/BitmapContext`: an RGBA context, 8 bits per component, device RGB,
  `premultipliedLast`; a sample is the four stored bytes of a pixel, each divided by 255, recorded
  with the kind `.sample`. The first row in memory is the topmost (its U1). User space has y upward.
- The center of a sampled pixel keeps at least 1.5 points from every edge of **every** candidate
  outline, not just of the expected one. The widths below (8 to 40) are chosen for that. The
  exceptions are U2 and U3, whose lines are thinner than that distance, and in U44 the sample
  (62,58) and the pixel block around it, which record a partly covered outline.
- Each probe takes samples inside and outside. Colors have unequal red, green and blue.
- Positions below are offsets in points: `S` is the start of a line that runs to the right, `V` a
  vertex, `w` the line width. The author places them so that the samples fall on pixel centers (or
  as near as the margins allow) and nothing needed leaves the bitmap.

## Oracle answers to unspecified behavior

Citations name public golden files (without the .json suffix) in
`conformance/goldens/CoreGraphics/Stroke/`. The corresponding Swift probes
specify the sample coordinates. Painted and clear refer to the recorded samples.

State
- U1. After setting only fill color, a context scaled by 16 strokes in opaque black.
  Center and 5 points off the line are painted, 11 points off and beyond both
  endpoints are clear, consistent with solid default width 1 and butt caps
  (`u01_defaults`). See U14 for default miter limit.
- U2. After width 12, setting 0 paints nothing. Setting -12 or -20 retains
  width 12, including a clear sample 8 off the path, unlike positive width 20
  (`u02_width_zero`, `u02_width_negative`, `u02_width_larger_negative`,
  `u02_width_positive`). All empty the path. With state width 20, rectangle
  width 0 paints nothing, width 12 paints at 4 but not 8 points from the
  edge, and width -12 uses the state's width 20: offsets 0, 4 and 8 are
  painted and samples 12 points inward and outward are clear.
  The subsequent line stroke still paints 6 points off the path
  (`u02_rect_width_zero`, `u02_rect_width_positive`,
  `u02_rect_width_negative`).
- U3. Width 0.25 centered on a row yields alpha 63/255 and premultiplied
  RGB (50,19,6)/255, while width 1 gives opaque ink. Other sampled rows
  are clear (`u03_width_quarter`, `u03_width_one`).
- U4. Restoring state restores width, cap, join, limit, dash and color:
  samples match restored width 24, square, miter, limit 10 and [40,40]
  (`u04_restoration`).
- U5. Attributes set after building the path apply at stroke time
  (`u05_late_attributes`).

Color and alpha
- U6. RGB clamps before premultiplication: opaque sample (1,0,0.4,1)
  and half-alpha sample (128,0,51,128)/255 (`u06_rgb_opaque`,
  `u06_rgb_half`). Gray and alpha clamp as documented: normal gray
  gives (54,54,54,153)/255, negative gray black with alpha 179/255,
  negative alpha preserves the ground, and gray over ground gives
  (63,127,89,255)/255 (`gray_normal`, `gray_clamped`, `gray_negative`,
  `gray_negative_alpha`, `gray_over_ground`).
- U7. sRGB yields premultiplied (143,54,18,179)/255 and generic gray
  (85,85,85,179)/255 (`u07_color_srgb`, `u07_color_gray`).
- U8. Global and color alpha 0.5 multiply to alpha 64/255. Copy blend
  replaces the opaque ground with that same premultiplied pixel
  (`u08_alpha_product`, `u08_alpha_copy`).
- U9. Overlap within one stroke is painted once. Crossing subpaths,
  self-crossing, crossing pairs and coincident opposite segments all
  have alpha 128/255 at the overlap (`u09_overlap_subpaths`,
  `u09_overlap_self_crossing`, `u09_overlap_pairs`, `u09_overlap_opposite`).
- U10. Fill and stroke composite in order. Translucent ink over opaque fill
  has alpha 1 on the inner half, 128/255 on the outer half. Opaque colors
  under global alpha 0.5 give inner alpha 192/255, outer and middle
  alpha 128/255 (`u10_combined_ink`, `u10_combined_global`).

Caps and joins
- U11. At width 24, endpoint offsets (6,0), (10,10), (14,0) are all clear
  for butt, only the first painted for round, the first two painted for
  square. The start shows corresponding extents. Slanted square caps
  follow the line direction (`u11_cap_*`, `u11_slanted_*`).
- U12. At width 32, outward corner offsets (13.5,13.5), (9.5,9.5),
  (4.5,4.5) are all painted for miter, last two for round and only
  last for bevel (`u12_join_miter`, `u12_join_round`, `u12_join_bevel`).
  This agrees with the chord of the triangular notch in [Qpath],
  contradicting the projection described on the bevel case page.
- U13. For apex arms (±28,-21), width 24, the sample 12 above the apex
  is clear at limit 1.2 and painted at 1.25 and 1.3. The comparison
  uses the inner-to-outer length divided by width, 1/sin(θ/2),
  retaining miter at equality in this geometry
  (`u13_limit_below`, `u13_limit_equal`, `u13_limit_above`).
- U14. Default retains miters at ratios 2, 4, 8, 9.5 and bevels at
  10.5, 12, 16 (`u14_default_limit_2`, `u14_default_limit_4`,
  `u14_default_limit_8`, `u14_default_limit_9_5`,
  `u14_default_limit_10_5`, `u14_default_limit_12`, `u14_default_limit_16`).
  The refined probes retain the miter at ratio 9.99 and bevel at computed
  ratios 10 and 10.01 (`u14_default_limit_9_99`, `u14_default_limit_10`,
  `u14_default_limit_10_01`). This brackets the default transition between
  9.99 and 10. U13 retains the miter at equality for its explicit limit of
  1.25 and exact apex geometry. The default-ratio-10 probe uses rounded
  coordinates for its apex arms, so its bevel does not establish a general
  strict comparison rule at equality. `u14_explicit_limit_10` sets limit 10
  on that same rounded geometry and bevels as the default does
  (`u14_explicit_limit_10`), and the default retains the miter at ratios
  9.999 and 9.9999 (`u14_default_limit_9_999`, `u14_default_limit_9_9999`).
  How equality up to rounding is compared stays open.
- U15. After limit 10, small, zero and negative limits produce bevels
  at the tested right angle (`u15_limit_small`, `u15_limit_zero`,
  `u15_limit_negative`).
- U16. Reversal A–B–A with miter or bevel leaves samples beyond B
  clear. Round paints 6 points past B, leaving diagonal and distant
  samples clear (`u16_reversal_bevel`, `u16_reversal_miter`,
  `u16_reversal_round`).
- U17. closePath produces a joined starting corner, even after an
  explicit line back to start. An explicit line alone leaves
  the outward corner sample clear (`u17_seam_closed`,
  `u17_seam_both`, `u17_seam_explicit`).

Degenerate paths
- U18. Width 24: lone move paints nothing for any cap. Equal-point line,
  move followed by closePath, and equal-point segment pair paint nothing
  with butt, a disc with round and samples consistent with a square of side
  24 rotated by 45 degrees with square caps. All four axial offsets 14
  are painted, diagonal offsets (7, 7) are painted, diagonal offsets
  (10, 10) are clear and axial offsets 20 are clear. A rotated square has
  corners about 16.97 points from the center along the axes
  (`u18_equal_square`, `u18_close_square`, `u18_pair_square`).
  All empty the path (`u18_move_*`, `u18_equal_*`,
  `u18_close_*`, `u18_pair_*`).
- U19. Empty path strokePath and five draw modes return normally,
  leaving bitmap samples clear and path empty (`u19_empty_*`).
- U20. Five points paint the same two complete pairs as four; three
  paint only the first pair. One or zero points paint nothing.
  All return normally and empty the earlier path (`u20_segments_five`,
  `u20_segments_four`, `u20_segments_three`, `u20_segments_one`,
  `u20_segments_none`).
- U21. With `stroke(_:)` and `strokeEllipse(in:)`, negative-width and
  -height rectangles and ellipses match
  standardized controls. Flat outlines paint the sampled middle
  but not beyond the ends. Point outlines paint nothing. All empty
  the path except null rectangles, which paint nothing and leave
  the earlier path nonempty, contrary to unconditional path clearing
  in [rect] and [ell] (`u21_stroke_*`, `u21_strokeellipse_*`).
- U22. For an 8×8 outline and width 24 the rectangle paints the center
  and sample 6 from it. The ellipse leaves those clear but paints
  samples 12 above and below its center. Both empty the path
  (`u22_stroke_small`, `u22_strokeellipse_small`). Two such ellipses in one
  `strokePath()`, each line crossing the other's hole, paint everywhere
  sampled around them but the point (70,64) between their centers
  (`u22_strokeellipse_pair`). With a [6,6] dash, one such ellipse of 8-point
  size leaves the four samples near its center clear and paints two of the
  four outer diagonals (`u22_strokeellipse_dashed`).

Dashes
- U23. [16] alternates paint and gap like [16,16]. [16,8,8] inverts
  paint/gap on its second repetition. Empty array restores solid
  stroke (`u23_dash_single`, `u23_dash_even`, `u23_dash_triple`,
  `u23_dash_cleared`).
- U24. For [16,16], samples at 4,12,20,28 are painted, painted,
  clear, clear at phase 0. Phase -8 gives clear, painted, painted,
  clear. Phase 40 matches 8 (painted, clear, clear, painted)
  (`u24_phase_0`, `u24_phase_minus_8`, `u24_phase_40`, `u24_phase_8`).
- U25. [0,16] produces dots with round and square caps, nothing
  with butt. [16,0] gives a solid stroke. [0,0] retains earlier
  [8,24] (`u25_zero_first_butt`, `u25_zero_first_round`,
  `u25_zero_first_square`, `u25_zero_second`, `u25_all_zero`).
- U26. [16,-8] returns normally and retains earlier [8,24].
  [16,8] replaces it (`u26_negative`, `u26_positive`).
- U27. Caps apply to each dash: 4 beyond the first dash is clear
  for butt and painted for round and square (`u27_dash_ends_butt`,
  `u27_dash_ends_round`, `u27_dash_ends_square`).
- U28. Each subpath and each segment pair restarts the pattern
  (`u28_restart_subpaths`, `u28_restart_pairs`).
- U29. Corner inside a dash paints the miter sample; corner
  in gap leaves it clear (`u29_corner_paint`, `u29_corner_gap`).
- U30. Closed square with [64,32] leaves the outward seam sample
  clear, consistent with separate butt ends (`u30_dashed_seam`).
  Additional probes on the same square use [50,30] (paint on both sides
  of the seam with the closing point inside a painted interval) and
  [300,20] (one painted interval longer than the perimeter). With butt
  caps and miter joins, both record the outward starting diagonal clear
  and the two adjacent side samples and inner diagonal painted
  (`u30_seam_meeting`, `u30_seam_full`). The latter also records the
  outward diagonal at the next corner painted. Both patterns are consistent
  with separate ends at the starting point, even when one dash traverses
  the entire closed contour.
- U31. Square at (64,64) of side 48 with first dash 30: direct stroke
  paints bottom-side samples x=84,92,102,108, while addRect plus
  strokePath paints x=68,74,84,92. Other sides are clear. This is
  consistent with direct stroke starting at lower right going left,
  and addRect starting lower left going right. Both ellipse variants
  with first dash 20.94 paint only the sample near 20 degrees,
  consistent with rightmost origin and counterclockwise direction
  (`u31_origin_rect_direct`, `u31_origin_rect_path`,
  `u31_origin_ellipse_direct`, `u31_origin_ellipse_path`).

Transformations and clips
- U32. Building at identity then scaling by 4 before stroke with
  width 4 paints 5 points off the original path, consistent with
  width 16 in device space (`u32_late_scale`).
- U33. Same late scale with [4,4]: offsets 26 and 38 device points
  clear and painted respectively, consistent with device lengths 16
  (`u33_late_dash_scale`).
- U34. Scale (4,1), width 8: sample 12 beside vertical line painted,
  6 above horizontal line clear, 10 beyond its round end painted,
  consistent with user-space stroke geometry (`u34_nonuniform`).
- U35. Scaled apex with limit 1.15 bevels, consistent with miter
  test in user space (`u35_miter_scaled`).
- U36. Rotation preserves relative cap samples; mirroring retains
  dash alignment to the path start (`u36_rotated`, `u36_mirrored`).
- U37. Horizontal path built before scaling x to zero still paints
  under width 16: samples 0 and 4 off the path painted, 12 clear,
  consistent with full width (`u37_singular`).
- U38. Rect and ellipse clips cut coverage while retaining dash
  alignment to the original path. A line outside the clip paints
  where its width reaches in. Sampled gaps and outside points
  remain clear (`u38_clip_rect`, `u38_clip_ellipse`). Round- and square-cap
  variants use a 16-point dash and 40-point gap. The cap of the first dash,
  which ends outside the clip, paints inside it at (50, 80). The gap at
  (62, 80) stays clear and the next dash and its cap keep their alignment.
  Samples (50, 90) and (70, 90) are painted with square caps and clear
  with round caps. Outside samples remain clear, consistent with applying
  the clip to the painted stroke including the original caps
  (`u38_clip_rect_round`, `u38_clip_rect_square`,
  `u38_clip_ellipse_round`, `u38_clip_ellipse_square`).

Drawing modes and enumerations
- U39. Open fillStroke subpath closes for fill only: outer sample
  of implicit closing edge clear, inner sample fill ink,
  explicit edges stroke ink (`u39_open_fillstroke`).
- U40. Same-direction nested rectangles: fillStroke fills center,
  eoFillStroke leaves it clear, both paint inner and outer strokes.
  Fill, eoFill, stroke match separate reference calls. Fill modes
  paint only fill color. All five empty the path
  (`u40_mode_*`, `u40_reference_*`).
- U41. Raw values: butt=0, round=1, square=2; miter=0, round=1,
  bevel=2; fill=0, eoFill=1, stroke=2, fillStroke=3, eoFillStroke=4.
  Named cases all round-trip. Each init(rawValue:) returns non-nil
  for all tested inputs (0 through 5, -1, Int32.max), including
  unnamed values. The returned rawValue equals every tested input in
  each enumeration, including 3, 4, 5, -1 and Int32.max
  (`u41_values_cglinecap`, `u41_values_cglinejoin`,
  `u41_values_cgpathdrawingmode`).

- U42. Both direct rectangle stroke overloads honor joins and miter limits at all
  four corners, including the lower-right starting corner (U31). At stroke width
  40, miter with limit 10 paints outward diagonal offsets (17,17), (12,12) and
  (7,7). Round paints the last two, bevel and miter with limit 1 paint only
  (7,7). All leave offset (24,24) clear. The results agree at every corner
  for both overloads, with state width 8 for the explicit-width overload
  (`u42_rect_state_miter`, `u42_rect_state_round`, `u42_rect_state_bevel`,
  `u42_rect_state_low_limit`, `u42_rect_explicit_miter`, `u42_rect_explicit_round`,
  `u42_rect_explicit_bevel`, `u42_rect_explicit_low_limit`).
- U43. With state width 24 and explicit width 16, `stroke(_:width:)`
  empties the current path for ordinary, negative-size, flat vertical,
  flat horizontal and point rectangles. Ordinary and negative-size rectangles
  have identical sampled outlines, with ink 4 points inside the left edge
  and clear samples 10 points inside. Flat rectangles paint the sampled middle
  and leave the samples beyond the ends clear. The point rectangle leaves all
  samples clear (`u43_rect_explicit_ordinary`, `u43_rect_explicit_negative_size`,
  `u43_rect_explicit_flat_vertical`, `u43_rect_explicit_flat_horizontal`,
  `u43_rect_explicit_point`). A null rectangle leaves the path nonempty and
  all samples clear, contrary to unconditional path clearing in [rect]
  (`u43_rect_explicit_null`). The ordinary rectangle with width 0 empties
  the path and leaves all samples clear. With width -16 it empties the path
  and paints the sample 10 points inside the left edge, consistent with using
  state width 24 (U2). The earlier path's sampled edge stays clear in all
  eight cases (`u43_rect_explicit_zero_width`, `u43_rect_explicit_negative_width`
  and the six probes above). See U21 for the overload without a width.

Curves tighter than the stroke
- U44. A half circle of radius 6 from `addArc`, a quadratic and a cubic curve
  whose tightest radius of curvature is about 3.6 and 5.1, each at width 24.
  Open, each paints a sampled point below the curve, on the far side of its
  center of curvature (`u44_arc_open`, `u44_quad_open`, `u44_cubic_open`).
  For the arc, closed with `closePath()` or crossed by a vertical segment of a
  second subpath, the sample (66,62), which the open arc paints and the other
  part also covers, is clear, for either direction of the segment
  (`u44_arc_closed`, `u44_arc_crossed_up`, `u44_arc_crossed_down`). The
  quadratic and cubic show no such clearing: closed, every sample near the
  curve is painted (`u44_quad_closed`, `u44_cubic_closed`); crossed, samples
  under the segment are painted in both directions and the clear samples near
  the curve lie outside it (`u44_quad_crossed_*`, `u44_cubic_crossed_*`).
  Width-40 probes sample their swept-back lobe under the closing line and the
  crossing segment (`u44_quad_wide_*`, `u44_cubic_wide_*`). All six samples near
  each curve are painted, open, closed and crossed in either direction, at the
  color's own alpha except one: (62,58) of the closed quadratic has alpha
  122/255 (`u44_quad_wide_closed`), a partly covered pixel on an outline
  inside the stroke. The same probe records every pixel of x 60...66,
  y 55...61 around it (key `outline`, rows from y 55 upward, x ascending)
  and shows a hole in the stroke above the middle of the closing line. Alpha out
  of 255, for x 60...66, where 128 is the color's own:

  | y | 60 | 61 | 62 | 63 | 64 | 65 | 66 |
  |---|---|---|---|---|---|---|---|
  | 61 | 128 | 128 | 128 | 128 | 128 | 128 | 128 |
  | 60 | 128 | 128 | 128 | 128 | 115 | 128 | 128 |
  | 59 | 128 | 128 | 128 | 105 | 9 | 105 | 128 |
  | 58 | 128 | 128 | 122 | 20 | 0 | 20 | 122 |
  | 57 | 128 | 128 | 46 | 0 | 0 | 0 | 46 |
  | 56 | 128 | 124 | 81 | 70 | 65 | 70 | 81 |
  | 55 | 128 | 128 | 128 | 128 | 128 | 128 | 128 |

## Not probed

The inputs named below would settle the remaining questions.

- `NaN` and infinite widths, limits, phases, lengths and coordinates; `.infinite` in `stroke(_:)`.
- Patterns with a very large number of dashes along a path (a tiny pattern on a long line).
- The pixels on the edges of strokes, and how a circle's inner and outer outline are approximated:
  whole bitmaps as in `CoreGraphics/EdgeCoverage` would settle it.
- Cusps, loops, dashes along Bézier curves, and joins between two curves.
- Drawing from more than one thread.

## Choices of the implementation

- A dash of no length with square caps paints a square that follows the path's direction
  (`u25_zero_first_square`); a segment of no length added to the path paints the rotated one (U18).
- Along a curve the outline is what the normal sweeps, with its sign (U22, U44); straight
  segments, their joins and the caps have positive orientation. The inner outline where a
  curve turns back is the sweep's own, which paints all of the block in U44; how the simulator
  comes to leave a hole there is not known from this one curve.
- Non-finite widths, miter limits, dash phases and lengths, and a dash pattern whose period
  overflows, trap with `nashiUnimplemented`. Not probed.

- `CGContext.addArc` takes its direction and number of turns from the sweeps the
  `CoreGraphics/CGPath` goldens record (`angular_sweep_*`). Not probed: clockwise sweeps of more
  than two turns in the other direction. Non-finite or negative radius, non-finite center or
  angles, and sweeps beyond 1024 turns trap with `nashiUnimplemented`.

## Probe coverage

The compile probes match every `compileProbe` in `api-docs/CoreGraphics.json` that names this area.
Public behavior probes use the `uNN_` prefix corresponding to U1–U44 above:

| Items | Public observations |
|---|---|
| U1–U5 | Default scaled stroke, explicit and exceptional widths (including the rectangle overload), subpixel coverage, restored attributes, and late-set attributes. |
| U6–U10 | RGB and gray clamping, CGColor sources, alpha product and copy composition, overlap within one stroke, and fill/stroke composition. The `gray_*` probes also cover normal gray, gray over an opaque ground, negative gray with an ordinary alpha, and negative alpha over the opaque ground. |
| U11–U17 | Horizontal and slanted cap extents (including axial and diagonal offsets from the slanted endpoint), right-angle joins, miter threshold and default, unusual limits, reversal and closure seams. |
| U18–U22 | Degenerate paths and segment pairs, with axial and diagonal samples that distinguish an axis-aligned square from a rotated square, empty draw modes, odd and empty point arrays, direct outlines with unusual rectangles, and an outline narrower than its stroke. |
| U23–U31 | Pattern repetition, phases, zero and negative lengths, caps at dash ends, restart across subpaths, corners and seams, and pattern origins on direct and built outlines, sampling both sides of each side midpoint as well as near corners. |
| U32–U38 | Late CTM changes, nonuniform scaling, miter under scaling, rotation, mirroring, singular CTM and rect/path clips with butt, round and square caps and sampled gaps. |
| U39–U41 | Open fill-and-stroke, nested outlines in all five modes with separate fill/stroke references, and the enum raw values, round trips and unnamed input checks. |
| U42 | Four corners of direct rectangles with both stroke overloads, three joins and a low miter limit. |
| U43 | Explicit-width rectangle path clearing and painting for ordinary, null, negative-size, flat and point rectangles, plus zero and negative explicit widths. |
| U44 | Arc, quadratic and cubic strokes tighter than half the width: open, closed, and crossed by a segment in each direction; wider quadratic and cubic strokes sampled in the swept-back lobe. |

The holdout set samples cap and join extents, dash phases, direct rectangular and elliptical outlines, nested outlines in the drawing modes, a miter near the default limit, overlapping narrow ellipses, and tight curves with other inputs. Its individual files are under `conformance/holdout/`.
