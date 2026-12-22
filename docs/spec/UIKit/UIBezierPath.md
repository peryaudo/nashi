<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIBezierPath

Spec memo for `UIBezierPath`, implemented in `Sources/UIKit/UIBezierPath*.swift` over `CGPath`.
Statements under "Documented behavior" are own-words summaries of the cited pages.
Public oracle observations are summarized below. Where they differ from the documentation,
the recorded observations govern.

## Sources

Read 2026-12-18, at most one page per second, reference pages in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`.
`B` stands for `https://developer.apple.com/documentation/uikit/uibezierpath`, `U` for
`https://developer.apple.com/documentation/uikit`, `C` for
`https://developer.apple.com/documentation/coregraphics`.

| Tag | Page |
|---|---|
| [B] | B |
| [init] | B/init() |
| [coder] | B/init(coder:) |
| [rect] | B/init(rect:) |
| [oval] | B/init(ovalin:) |
| [round] | B/init(roundedrect:cornerradius:) |
| [corners] | B/init(roundedrect:byroundingcorners:cornerradii:) |
| [arcInit] | B/init(arccenter:radius:startangle:endangle:clockwise:) |
| [cgInit] | B/init(cgpath:)-833n8 |
| [move] | B/move(to:) |
| [line] | B/addline(to:) |
| [arc] | B/addarc(withcenter:radius:startangle:endangle:clockwise:) |
| [curve] | B/addcurve(to:controlpoint1:controlpoint2:) |
| [quad] | B/addquadcurve(to:controlpoint:) |
| [close] | B/close() |
| [remove] | B/removeallpoints() |
| [append] | B/append(_:) |
| [rev] | B/reversing() |
| [apply] | B/apply(_:) |
| [cg] | B/cgpath |
| [cur] | B/currentpoint |
| [empty] | B/isempty |
| [bounds] | B/bounds |
| [contains] | B/contains(_:) |
| [width] | B/linewidth |
| [cap] | B/linecapstyle, C/cglinecap with the pages of `butt`, `round` and `square` |
| [join] | B/linejoinstyle, C/cglinejoin with the pages of `miter`, `round` and `bevel` |
| [miter] | B/miterlimit |
| [flat] | B/flatness |
| [eo] | B/usesevenoddfillrule |
| [dash] | B/setlinedash(_:count:phase:), B/getlinedash(_:count:phase:) |
| [fill] | B/fill(), B/fill(with:alpha:) |
| [stroke] | B/stroke(), B/stroke(with:alpha:) |
| [clip] | B/addclip() |
| [RC] | U/uirectcorner, with the pages of `init(rawValue:)`, `topLeft`, `topRight`, `bottomLeft`, `bottomRight`, `allCorners` |
| [el] | C/cgpath, C/cgpath/applywithblock(_:), C/cgpathelement, C/cgpathelementtype, with the pages of `addQuadCurveToPoint` and `closeSubpath` |
| [R] | U/uigraphicsimagerenderer, with the pages of `init(size:format:)` and `image(actions:)`; U/uigraphicsrenderercontext/cgcontext |
| [RF] | U/uigraphicsimagerendererformat, with the pages of `scale`, `opaque`, `preferredRange`, `Range.standard` |
| [color] | U/uicolor/setfill(), U/uicolor/setstroke() |
| [img] | U/uiimage/cgimage, C/cgcontext/draw(_:in:bytiling:) |
| [G] | https://developer.apple.com/library/archive/documentation/2DDrawing/Conceptual/DrawingPrintingiOS/BezierPaths/BezierPaths.html (archived Drawing and Printing Guide for iOS, 2012) |

`docs/spec/CoreGraphics/BitmapContext.md` is cited as [BC] for what its goldens record of `CGContext`
and `CGPath`.

## Scope

The entries of `api-docs/UIKit.json` with `"area": "UIKit/UIBezierPath"`: the class with every
documented member and conformance, and the option set `UIRectCorner`, whole.

- Every member [B] lists has an entry (compared with the page 2026-12-19; `membersTranscribed` true).
  No member of `CGContext` is among them.
- `init(CGPath:)` (B/init(cgpath:)-7bop1) and `init(ovalInRect:)` (B/init(ovalinrect:)) have pages with a
  declaration, the availability of the class and no text. The pages mark neither as deprecated.
  The oracle's initial compiler run rejected `init(CGPath:)` as obsoleted in Swift 3 and renamed
  to `init(cgPath:)`, and `init(ovalInRect:)` as obsoleted in Swift 3 and renamed to `init(ovalIn:)`
  (recorded in commit `9f5cb0637d`). Both documented spellings are unavailable in current Swift.
  Their inventory entries carry null availability for every listed platform, `deprecated: false`
  and `compileProbe: null`. The probes `compile_UIBezierPath_init_selector_CGPath` and
  `compile_UIBezierPath_init_selector_ovalInRect` now compile `init(cgPath:)` and `init(ovalIn:)`,
  respectively.
- `CGLineCap` and `CGLineJoin` belong to `CoreGraphics/Stroke`; `CGPath`, its elements and
  `applyWithBlock(_:)` to `CoreGraphics/CGPath`; `CGBlendMode` to
  `CoreGraphics/BlendModes`; the renderer and its format to `UIKit/UIGraphicsImageRenderer`;
  `UIColor` to `UIKit/UIColor`; `UIImage` to `UIKit/UIImage`. Probes use them without this area listing them.
- Pixels on the edge of a shape are `CoreGraphics/EdgeCoverage`. What the other blend modes compute is
  `CoreGraphics/BlendModes`; here `fill(with:alpha:)` and `stroke(with:alpha:)` use `normal` and `copy`.
- The archiving behind `NSCoding`, `NSSecureCoding` and `init(coder:)` is declared and only compiled.
- `SendableMetatype`, which [RC] lists, has no entry.
- The entries of `UIRectCorner` carry only watchOS 2.0, the one version its pages state. For both types
  a platform without a version on the page is left out.

Compile probes: each entry names its probe in `compileProbe`. The conformances are in three groups:
`compile_conformances_UIBezierPath`, `compile_conformances_UIBezierPath_coding` (the three of
archiving and copying) and `compile_conformances_UIRectCorner`.

## Documented behavior

Coordinates: the default UIKit system, origin at the upper left, y downward [RC]. Directions and
angles below are as seen in it.

Construction
- `init()` gives an empty path [init]. Its current point is undefined until `move(to:)` [B]; the
  property reads (0, 0) for an empty path [cur].
- `init(rect:)`: one closed subpath that starts at the origin of the rectangle and goes clockwise [rect].
  [rev] describes a rectangle's direction as counterclockwise; the two pages disagree (Q2).
- `init(ovalIn:)`: one closed subpath of Bézier curves approximating the inscribed oval, clockwise [oval].
- `init(roundedRect:cornerRadius:)`: one closed subpath of lines and curves, clockwise. Radius 0 gives
  square corners, and a radius above half the width or height is clamped to that half [round].
- `init(roundedRect:byRoundingCorners:cornerRadii:)`: the same, rounding only the corners in the set; the
  radii are a `CGSize`, with the same clamp [corners].
- `init(arcCenter:radius:startAngle:endAngle:clockwise:)`: one open subpath on the circle. Angles are in
  radians, 0 on the positive x axis. From 0 to π, `clockwise: true` gives the lower half of the circle
  on screen and `false` the upper half. The current point ends at the end angle [arcInit].
- `init(cgPath:)` starts from the contents of a Core Graphics path [cgInit].

Building
- `move(to:)` ends the current subpath without closing it and sets the current point [move].
- `addLine(to:)`, `addCurve(to:controlPoint1:controlPoint2:)` and `addQuadCurve(to:controlPoint:)` go
  from the current point to the end point, which becomes the current point. On an empty path they do
  nothing [line] [curve] [quad].
- `addArc(...)` adds an arc, with the angles and direction of the initializer, beginning at the current
  point; the current point moves to the end of the arc [arc]. The page does not say how a current point
  that is not the start of the arc is joined to it.
- `close()` adds a line from the last point of the subpath to its first, which becomes the current point [close].
- `removeAllPoints()` removes every subpath [remove].
- `append(_:)` adds the commands of the other path at the end, without a connection of its own making [append].
- `reversing()` returns a new path of the same shape with each subpath reversed separately [rev].
- `apply(_:)` transforms the points at once and for good [apply].

Reading
- `cgPath` reads as an immutable snapshot, documented as valid until the next change of the path; setting
  it copies the given path [cg]. A path built with the mutable Core Graphics type can be assigned [G].
- `isEmpty` is false as soon as there is any element, a lone `move(to:)` included [empty].
- `bounds` encloses every point, control points of curves included [bounds].
- `contains(_:)` is true for a point in a closed subpath that a fill would paint, under the path's own
  fill rule; a point inside an open subpath is not contained, even though a fill paints it [contains].
  [G] says the same, and that a point on a closed subpath counts as contained.

Attributes
- They belong to the path as a whole, all subpaths alike [B].

| Property | Type | Default | Page |
|---|---|---|---|
| `lineWidth` | `CGFloat` | 1 | [width] |
| `lineCapStyle` | `CGLineCap` | `butt` | [cap] |
| `lineJoinStyle` | `CGLineJoin` | `miter` | [join] |
| `miterLimit` | `CGFloat` | 10 | [miter] |
| `flatness` | `CGFloat` | 0.6 | [flat] |
| `usesEvenOddFillRule` | `Bool` | false | [eo] |

- A width of 0 is the thinnest line the device can draw [width].
- Caps apply to the ends of open subpaths only. `butt` ends at the end point; `square` and `round` reach
  half the line width further, `round` as a half disc [cap].
- `miter` extends the outer sides until they meet, unless the miter length divided by the width is above
  the limit; then the join is a bevel [join] [miter]. `round` rounds the outer corner with a radius of half the
  width, `bevel` cuts it off [join].
- `flatness` is the largest allowed distance in pixels between the true and the drawn curve [flat].
- `setLineDash(_:count:phase:)` takes `count` lengths, alternately painted and unpainted, in points, and
  the distance into the pattern at which the line starts. For 5-2-3-2 the pattern's length is 12 and
  phase 6 starts in the middle of the first gap [dash].
- `getLineDash(_:count:phase:)` writes the lengths, their number and the phase through whichever
  pointers are not nil. A first call without the array gives the count needed [dash].

Drawing, in the current context
- The geometry is drawn in the user coordinates of the context [G].
- `fill()` paints with the current fill color, open subpaths taken as closed, under the path's own fill rule
  [fill] [eo]. `stroke()` paints a line centered on the path with the current stroke color and the
  path's attributes [stroke] [B], which take the place of the context's [G].
- `fill(with:alpha:)` and `stroke(with:alpha:)` do so with a blend mode and an alpha clamped to 0...1.
- All four save the graphics state before drawing and restore it after [fill] [stroke].
- `addClip()` intersects the clip with the fill area of the path under its own fill rule. Only restoring
  a saved state widens the clip again [clip].
- `UIColor.setFill()` and `setStroke()` set the colors [color].

`UIRectCorner` is an option set over `UInt` with the four corners and `allCorners`, named for an
untransformed rectangle in the default coordinates [RC]. The raw values are not on the pages.

## How the probes record

- **Elements.** Walk `cgPath.applyWithBlock(_:)` [el] and record, per element in order, its kind and its
  points: 1 for a move and a line, 2 for a quadratic curve (control, end), 3 for a cubic (two
  controls, end), 0 for a close. Read no more points than the kind has. Copy them out inside the block.
- Coordinates, `bounds` and `currentPoint` are recorded as plain numbers (PROMPT.md §7.3, general
  floating point, 1e-6), never as a frame: one pixel of tolerance would hide the answers.
  If a value is not finite, record that as a string.
- **Pixels.** Draw in `UIGraphicsImageRenderer(size:format:)` with `scale` 1, `opaque` false and
  `preferredRange` `.standard` [RF], and keep the result of `image(actions:)`. Draw its `cgImage` [img]
  into an RGBA `premultipliedLast` device RGB bitmap of the same size as [BC] makes it, over the whole
  bitmap, and read the bytes there. The first row in memory is the top [BC], so row and column are the
  UIKit y and x. Record as `.sample`, premultiplied. Do not read the renderer's own memory: its pixel
  format is the system's choice [RF].
- A control probe fills one off-center rectangle with a plain `cgContext.fill(_:)` in unequal red, green
  and blue, and fixes row order, channel order and colors before any path is drawn.
- The center of a sampled pixel keeps at least 1.5 points from every edge of the painted region;
  each probe samples inside and outside. Shapes are off-center and not symmetric.
- Colors have unequal components. They are set explicitly in each probe: the colors a renderer's context
  starts with belong to `UIKit/UIGraphicsImageRenderer`.
- All probes run on the main thread.

## Public oracle answers

All probe names below refer to JSON goldens under `conformance/goldens/UIKit/UIBezierPath/`.
The 47 compile goldens record `compiles: true`, including the three conformance groups and
the option set's members on iOS.

Elements of the initializers

- Q1. `rect_normal`: move to (10,20), lines to (40,20), (40,60), (10,60), then close.
  Negative dimensions are standardized (`rect_negative`). Zero width and zero size retain
  all five elements (`rect_zero_width`, `rect_zero`). A null rectangle retains the same
  commands with infinite coordinates and is nonempty (`rect_null`).
- Q2. The rectangle, oval and rounded shapes traverse clockwise in UIKit coordinates
  (`rect_normal`, `oval_normal`, `rounded_normal`, `corners_all`). This agrees with the
  initializer pages and contradicts [rev] for the rectangle.
- Q3. `oval_normal`, `oval_square`: start at the right midpoint, four cubics through the
  bottom, left, top and right midpoints, then close. Controls are recorded in the goldens
  (e.g. first control (70,51.045695) for the oblong). Negative size is standardized
  (`oval_negative`); zero width retains four degenerate cubics and close (`oval_zero_width`).
- Q4. `rounded_normal`: start (40.5733,20), leave the top side at (179.4267,20).
  Each corner uses three cubics with a redundant line after the first cubic. The
  offset along the side is 30.5733 for radius 20. The final element is a line to the
  start, without a close element, contrary to the closed-subpath description in [round].
- Q5. For the 100-square, start offsets are 15.28665, 38.216625 and 45.85995 for
  radii 10, 25 and 30 (`rounded_square_10`, `rounded_square_25`, `rounded_square_30`).
  Radii 31, 32 and 32.5 retain the three nondegenerate corner cubics and start at
  offsets 47.388615, 48.91728 and 49.681612 (`rounded_square_31`, `rounded_square_32`,
  `rounded_square_32_5`). At 33 the geometry is a full round with zero-length elements
  surrounding each quarter-circle cubic. Radii 33, 34, 35, 40, 49, 50, 51 and 80
  give identical elements (`rounded_square_33`, `rounded_square_34`, `rounded_square_35`,
  `rounded_square_40`, `rounded_square_49`, `rounded_square_50`, `rounded_square_51`,
  `rounded_square_80`). This reaches the full round before half the side. The transition
  scales with the side in the measured squares: for side lengths 50 and 200, the
  radius-to-side ratios 0.31, 0.32 and 0.325 retain the three corner cubics, while 0.33
  and 0.34 yield the full round (`rounded_square_size_50_ratio_31`,
  `rounded_square_size_50_ratio_32`, `rounded_square_size_50_ratio_32_5`,
  `rounded_square_size_50_ratio_33`, `rounded_square_size_50_ratio_34`,
  `rounded_square_size_200_ratio_31`, `rounded_square_size_200_ratio_32`,
  `rounded_square_size_200_ratio_32_5`, `rounded_square_size_200_ratio_33`,
  `rounded_square_size_200_ratio_34`). For the 200-by-60 oblong,
  `rounded_oblong_15` has offset 22.929975 on each axis, `rounded_oblong_25` and
  `rounded_oblong_30` have collapsed vertical side segments and changed corner controls,
  and `rounded_oblong_90` starts at (100,0) with a quarter circle from (170,0) to
  (200,30). The larger horizontal offset contradicts a uniform clamp to the shorter half-side.
  `rounded_oblong_19` still has three nondegenerate corner cubics, whereas the vertical
  side is collapsed from radius 20 through 65, with identical upper-right cubic controls
  and changing horizontal start offsets (`rounded_oblong_20`, `rounded_oblong_25`,
  `rounded_oblong_30`, `rounded_oblong_35`, `rounded_oblong_40`, `rounded_oblong_60`,
  `rounded_oblong_65`). At radius 66 both side offsets are half their respective lengths
  and the elements match radius 90 (`rounded_oblong_66`, `rounded_oblong_90`).
  For the 60-by-200 rectangle, the analogous side collapse occurs between 19 and 20
  on the horizontal side and between 65 and 66 on the vertical side. The intermediate
  upper-right controls remain identical from 20 through 65, while the vertical end
  of the following line changes (`rounded_tall_15`, `rounded_tall_19`, `rounded_tall_20`,
  `rounded_tall_25`, `rounded_tall_30`, `rounded_tall_35`, `rounded_tall_40`,
  `rounded_tall_60`, `rounded_tall_65`, `rounded_tall_66`, `rounded_tall_90`).
- Q6. `rounded_zero` has square corners, an explicit return line and another redundant
  line, no close. `rounded_negative_radius` extends outside the input rectangle.
  `rounded_negative_size` traverses the negative-size rectangle with round corners and
  degenerate segments, bounds (-190,-140,200,160).
- Q7. `corners_top_left`, `corners_top_right`, `corners_bottom_left`,
  `corners_bottom_right` round the respective named screen corners.
  `corners_diagonal` rounds top-left and bottom-right, `corners_all` matches
  `rounded_normal`, and `corners_none` matches `rounded_zero`. All end with a
  return line instead of a close, contrary to [corners]' closed-path description.
  On a 160-by-80 rectangle, the oversized radii affect the selected corners jointly.
  At 36 the single and diagonal cases retain ordinary corner cubics, with 10 and 14
  elements respectively (`corners_single_oversized_36`, `corners_diagonal_oversized_36`).
  The same-side and three-corner cases already have collapsed vertical segments and
  altered controls (`corners_same_side_oversized_36`, `corners_three_oversized_36`).
  At 55 the single and diagonal cases have collapsed vertical segments and degenerate
  cubics at unrounded corners (`corners_single_oversized_55`, `corners_diagonal_oversized_55`).
  The same-side case preserves the corner controls from radius 36 with changed horizontal
  offsets (`corners_same_side_oversized_55`). The three-corner case starts at the top
  midpoint and has 22 elements (`corners_three_oversized_55`). At 120 all four cases
  start at (90,20). The single and same-side cases retain sharp unselected corners
  with degenerate cubic elements, while the diagonal and three-corner cases give
  identical fully rounded geometry (`corners_single_oversized_120`,
  `corners_same_side_oversized_120`, `corners_diagonal_oversized_120`,
  `corners_three_oversized_120`).
- Q8. `corners_unequal` uses the width 40 for both axes (start offset 61.1466).
  `corners_zero_x` gives square corners, `corners_zero_y` matches radius 20.
  `corners_clamp` starts (110,20) and has a circular quarter from (130,20) to
  (210,100), with degenerate elements around it. `corners_negative` extends
  outside the rectangle. These observations contradict independent elliptical radii.
- Q9. `corner_values` records 1, 2, 4, 8, 18446744073709551615 in the stated
  corner order. The union of the four differs from allCorners; unknown bit 256 survives.

Arcs

- Q10. `arc_quarter_true`, `arc_quarter_false`, `arc_three_quarters_true`,
  `arc_three_quarters_false`, `arc_full_true`, `arc_full_false`: start at
  (90,60), cubics divided at quarter turns with a final partial turn. The true
  quarter has controls (90,82.09139), (72.09139,100) and end (50,100). Full
  turns have four cubics and no close. Both directions of a positive full turn
  produce a circle.
- Q11. `arc_negative_angle_true` and `arc_backward_true` take three quarter turns
  clockwise; the corresponding false probes take one counterclockwise.
  `arc_extra_turn_true` gives six cubics while `arc_extra_turn_false` gives two.
  `arc_two_turns_true` gives eight cubics while `arc_two_turns_false` gives only
  a move. `arc_full_backward_false` gives four and `arc_full_backward_true` only a
  move. Equal angles give one move (`arc_equal_true`, `arc_equal_false`).
- Q12. `arc_radius_zero` has a move and degenerate cubic at the center.
  `arc_radius_negative` starts on the opposite side (10,60) and ends at (50,20).
- Q13. `add_arc_elsewhere` adds a connecting line, `add_arc_aligned` adds even
  a zero-length line, and `add_arc_empty` starts with a move.
- Q14. `add_arc_closed` appends a line directly after the close to (90,60),
  then the arc cubic, without an intervening move.

Building and state

- Q15. `line_empty`, `cubic_empty`, `quad_empty` stay empty with current
  point (0,0), null bounds and no elements.
- Q16. `move_twice` replaces the first lone move. `move_trailing` retains a
  move after a drawn segment.
- Q17. `close_empty` stays empty; `close_move` adds a close to a lone move;
  `close_twice` equals `close_normal`; `close_already_at_origin` retains
  the explicit return line and close.
- Q18. `close_normal` has current point (10,20), the first point, as documented.
  `line_after_close`, `quad_after_close`, `cubic_after_close` append their
  corresponding element immediately after the close with no move.
- Q19. `quad_normal` retains a quadratic element with its original control.
- Q20. `remove_all`, `remove_empty` give the empty state with null bounds
  and (0,0) current point. All changed attributes survive in `remove_all`.
  `remove_then_rebuild` can start a fresh subpath.
- Q21. `append_rect` appends the rectangle's five commands independently,
  ending at its start. `append_empty` leaves the line intact. `append_self`
  duplicates the line subpath. `append_attributes` preserves receiver attributes.
- Q22. `reverse_rect` starts at the last explicit vertex (10,60) and
  walks back to (10,20), then closes. `reverse_polyline` starts at its last
  point. `reverse_curves` exchanges cubic controls and preserves the quadratic
  control. `reverse_mixed` preserves subpath order.
- Q23. `reverse_empty` remains empty, `reverse_move` retains the move,
  and `reverse_after_close` yields move (80,20), line (0,0), move (40,50),
  line (10,20), close. `reverse_attributes` resets every attribute to its
  default, including dash and fill rule.
- Q24. `apply_translation`, `apply_scale`, `apply_rotation`,
  `apply_singular` record the transformed coordinates including controls,
  endpoint and tight bounds. Zero x scale collapses x to zero.
  `apply_empty` remains empty, and `apply_attributes` keeps every attribute.
- Q25. `copy_independence` records equal initial geometry and all
  attributes. Removing the original's points leaves the copy's geometry intact,
  and moving the copy leaves the original empty.
- Q26. `equality_hash` records equality true for distinct equal paths,
  a copy and self, while hash equality is false, false, true respectively.
  Equal paths can have unequal hashes.
  Changing one of `lineWidth`, `lineCapStyle`, `lineJoinStyle`, `miterLimit`, `flatness`,
  `usesEvenOddFillRule` or the dash (presence, lengths or phase) on one of two equal paths makes
  them unequal both ways (the `equality_*` probes named after each, with `equality_dash_pattern`
  and `equality_dash_phase`).

Reading

- Q27. `bounds_empty` is null, `bounds_move` is (30,40,0,0),
  `bounds_horizontal` is (10,20,40,0), and `bounds_distant_move` includes
  the distant move in (10,20,290,380). `bounds_controls` gives
  (4.725849,19.556909,75.274151,49.67386), excluding external control points,
  contrary to [bounds].
- Q28. `cgpath_snapshot` records the old elements unchanged after an
  additional line, and reports true for `is CGMutablePath`.
- Q29. `cgpath_initializer` and `cgpath_setter` retain the initial two
  elements despite later mutation of the supplied path. The initializer has
  default attributes and the setter retains changed attributes.
  `cgpath_set_empty` gives the empty state.
- Q30. `contains_open` and `contains_mixed` report true for points in
  open subpaths, contrary to [contains] and [G].
- Q31. `contains_rect_edges` reports true at all four sides and corners.
  `contains_closed` reports true at the interior and diagonal sample.
- Q32. `contains_nested_winding` includes the hole; `contains_nested_even_odd`
  and `contains_nested_reversed` exclude it. `contains_empty` is false throughout.

Attributes

- Q33. `defaults_empty`, `defaults_rect`, `defaults_oval`,
  `defaults_rounded`, `defaults_corners`, `defaults_arc`, `defaults_cgpath`
  agree with the documented table, with `flatness == 0.6` true and empty dash.
- Q34. `attribute_lineWidth`, `attribute_miterLimit`, `attribute_flatness`
  store zero and the tested negative values unchanged. `attribute_lineCapStyle`,
  `attribute_lineJoinStyle` and `attribute_usesEvenOddFillRule` read back
  the assigned values.
- Q35. `dash_default` leaves the buffer untouched, count and phase zero.
  `dash_even` returns [5,2,3,2], phase 6, count 4. `dash_odd` returns
  three lengths unchanged. `dash_negative_phase` and `dash_large_phase`
  preserve -3 and 30. `dash_clear` and `dash_clear_phase` both return
  zero count and phase and leave the array untouched.
- Q36. `dash_even` writes all four lengths despite input count 2,
  replacing count with 4 and leaving the extra four buffer slots untouched.

Drawing

`renderer_control` confirms the pixel method: the interior (30,40) records
(0.8,0.301961,0.101961,1), and (30,90) and (10,40) remain transparent.
The sample rows confirm the intended top-down orientation and channel order.

- Q37. `fill_open_triangle` paints the interior, `fill_nested_false`
  includes the inner rectangle, `fill_nested_true` excludes it, and
  `fill_width` shows no expansion from the line width.
- Q38. `stroke_cap_butt`, `stroke_cap_round`, `stroke_cap_square`
  confirm the documented cap coverage at the sampled positions.
- Q39. `stroke_join_miter`, `stroke_join_round`, `stroke_join_bevel`
  confirm the documented join coverage. `stroke_miter_limit_10` and
  `stroke_miter_limit_4` paint the sampled acute tip, `stroke_miter_limit_3`
  cuts it off.
- Q40. `stroke_dash_phase_0` and `stroke_dash_phase_15` show the phase
  shift. `stroke_dash_subpaths` restarts on the second subpath;
  `stroke_dash_corner` continues across the corner; `stroke_dash_odd`
  alternates paint/gap across the second pattern repetition.
- Q41. `stroke_zero_line_butt`, `stroke_zero_close_butt` paint nothing
  at the samples. `stroke_zero_line_round`, `stroke_zero_close_round`
  paint the center and nearby axial point. `stroke_zero_line_square` and
  `stroke_zero_close_square` give matching samples, painting the center,
  axial offsets 5, 9, 14 and -15 in the tested directions, but leaving both
  near diagonal samples transparent. These samples fit a rotated square.
- Q42. `stroke_crossing` gives the crossing and both ordinary line
  samples identical premultiplied color (0.101961,0.34902,0.2,0.501961),
  consistent with a single composite.
- Q43. `stroke_width_zero` and `stroke_width_negative` paint none
  of the sampled points. This does not resolve edge coverage of width zero.
- Q44. `stroke_overrides_context` paints the narrow path width, while
  `stroke_overrides_dash` retains the context's dash when the path has
  none, contrary to a blanket replacement of context attributes in [G].
- Q45. `stroke_restores_context`, `fill_restores_context`,
  `stroke_restores_blend_and_color`, `fill_restores_blend_and_color`
  show that the prior context width, dash, blend mode and colors are
  retained for subsequent CGContext drawing.
- Q46. `context_path_fill` and `context_path_addClip` both include
  the existing context rectangle along with the supplied path and
  consume the context path (`pathEmpty` true).
- Q47. `stroke_transformed` confirms the sampled width and dash
  transform with the context.
- Q48. `fill_context_alpha_false` and `fill_context_alpha_true`
  both yield alpha 0.501961, so explicit alpha replaces the context
  alpha in this case. `fill_context_copy` retains the context copy mode.
- Q49. The `fill_blend_*` and `stroke_blend_*` goldens record matching
  results for each tested mode, explicit alpha (-0.5, 0.5, 1.5) and source
  alpha (0.5, 1). Explicit alpha clamps to 0...1. Normal composites onto
  the background, copy replaces it with the premultiplied source at
  the resulting alpha, including transparent black at negative alpha.
  Outside samples keep the background.
- Q50. `clip_rect` clips outside, `clip_nested_winding` retains the
  inner rectangle, `clip_nested_even` excludes it, `clip_intersection`
  retains only the intersection, `clip_open` treats the triangle as
  closed, and `clip_restored` paints everywhere sampled after restoration.
- Q51. `clip_empty_restricted` keeps the existing restricted clip.
- Q52. `fill_without_context`, `stroke_without_context`,
  `addClip_without_context` all record return.

## Rounded rectangles

The model behind the elements of Q4–Q8, with the multipliers read from the public `rounded_*` and
`corners_*` goldens. `w`, `h` are the rectangle's signed size and `r` the radius (the width of
`cornerRadii`). Corners are drawn top right, bottom right, bottom left, top left, between a move and a
final line to the same point on the top side.

- A side is *collapsed* when it has `n > 0` rounded corners and `1.528665 r > length / n`. Its
  corners then use the middle of the side.
- A rounded corner with neither side collapsed reaches `1.528665 r` along each and is three cubics
  in proportion to `r` (`rounded_normal`, `corners_single_oversized_36`).
- With one side collapsed it is in proportion to `R`, half that side, instead, except that the
  full side is still joined at `1.528665 r` from the corner (`rounded_oblong_20`, `rounded_tall_40`,
  and `corners_long_side_100x90_40`, where the collapsed side is the longer one).
- With both collapsed it is one quarter circle of radius `R = min(w, h) / 2` if all four corners are rounded
  (`rounded_square_33`, `corners_clamp`) and of radius `0.93124985 R` if not
  (`corners_single_oversized_120`, `corners_same_side_oversized_120`, `corners_three_oversized_55`,
  `corners_single_200x120_150`, `corners_single_80x160_150`, `corners_same_side_120x120_150`).
- An unrounded corner is one line, or five elements of no length when a side it touches is collapsed.
- A set holding two opposite corners draws all four rounded at large radii. The goldens show it at
  `r = 120` in 160 by 80 (`corners_diagonal_oversized_120`, `corners_three_oversized_120`) and not at
  `r = 100` there, nor at `r = 110` in 200 by 60 (`corners_diagonal_160x80_100`,
  `corners_diagonal_200x60_110`). The threshold used here, `1.528665 r > w` and `1.528665 r > h`, is an
  inference from the collapse rule that fits these; no golden pins it yet.

## Asked, no golden yet

The threshold above, one radius on each side of the predicted value (top right and bottom left):
`corners_diagonal_160x80_104` and `_105`, `corners_diagonal_200x60_130` and `_131`, and the tall
`corners_diagonal_80x160_104` and `_105`.

## Not probed

Each is "Unspecified: confirm with a probe"; the inputs named would settle it.

- `NaN` and infinite coordinates, radii, angles, widths and transforms; very large angles.
- `setLineDash` with a negative length, all lengths 0, a negative count, or a nil pattern with a count above 0.
- `init(coder:)`: a path with curves, a dash and every attribute changed, archived with
  `NSKeyedArchiver` and read back, and data of another class. `supportsSecureCoding`.
- The visible effect of `flatness`: an oval filled with flatness 0.1 and 20, at points near its edge.
- `description` and `debugDescription`.
- The behavior of a subclass that overrides a member.
- Use from more than one thread.
- Rounded rectangles: the exact radius at which two opposite corners round all four. The goldens
  put it above 100 and at most 120 in 160 by 80; `1.528665 r > w` puts it at 105, which radii 104
  and 105 would confirm. Also a partial corner set with a negative size, and a null or infinite
  rectangle.
- `append(_:)` to a path that ends in a lone move. `move(to:)` with a non-finite point.

## Holdout coverage

The holdout samples shape construction, arc sweeps and connections, path building,
clearing, append, reversal, transforms, copying, bounds and Core Graphics path assignment,
containment, attribute storage, dash retrieval, partial-corner rounded rectangles with large radii,
equality under differing attributes, and renderer fill, stroke and clipping.
Each behavior has a public counterpart. The protected sources are under
`conformance/holdout/`.
