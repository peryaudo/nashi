<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/CGPath

Spec memo for `CGPath` and `CGMutablePath` as values, apart from drawing (PROMPT.md §7.6).
"Documented behavior" is an own-words summary of the cited pages.
"Candidate rules" is Nashi's own derivation, to be checked. "Recorded by the oracle" holds what the
goldens of this area say. The latest oracle run (3dfecddec0) is incorporated below.

## Sources

Read 2026-12-18, one page at a time, reference pages in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`.
`D` stands for `https://developer.apple.com/documentation/coregraphics`, `P` for `D/cgpath`, `M` for
`D/cgmutablepath`.

| Tag | Page |
|---|---|
| [P], [M] | P, M |
| [iR], [iE], [iRR] | P/init(rect:transform:), P/init(ellipsein:transform:), P/init(roundedrect:cornerwidth:cornerheight:transform:) |
| [copy] | P/copy(), P/mutablecopy(), P/mutablecopy(using:) |
| [empty], [cur] | P/isempty, P/currentpoint |
| [isRect] | P/isrect(_:) |
| [bb], [bbp] | P/boundingbox, P/boundingboxofpath |
| [cont], [cCont] | P/contains(_:using:transform:), D/cgpathcontainspoint |
| [apply], [block] | P/apply(info:function:), P/applywithblock(_:) |
| [fn] | D/cgpathapplierfunction, D/cgpathapplyblock |
| [el], [ty] | D/cgpathelement, D/cgpathelementtype, and their member pages |
| [new] | M/init() |
| [move], [cMove] | M/move(to:transform:), D/cgpathmovetopoint |
| [line], [cLine] | M/addline(to:transform:), D/cgpathaddlinetopoint |
| [lines] | M/addlines(between:transform:), D/cgpathaddlines |
| [quad], [cQuad] | M/addquadcurve(to:control:transform:), D/cgpathaddquadcurvetopoint |
| [cubic], [cCubic] | M/addcurve(to:control1:control2:transform:), D/cgpathaddcurvetopoint |
| [rect], [cRect] | M/addrect(_:transform:), D/cgpathaddrect |
| [rects] | M/addrects(_:transform:), D/cgpathaddrects |
| [ell] | M/addellipse(in:transform:), D/cgpathaddellipseinrect |
| [rr] | M/addroundedrect(in:cornerwidth:cornerheight:transform:), D/cgpathaddroundedrect |
| [arc], [cArc] | M/addarc(center:radius:startangle:endangle:clockwise:transform:), D/cgpathaddarc |
| [rel], [cRel] | M/addrelativearc(center:radius:startangle:delta:transform:), D/cgpathaddrelativearc |
| [tan], [cTan] | M/addarc(tangent1end:tangent2end:radius:transform:), D/cgpathaddarctopoint |
| [path] | M/addpath(_:transform:), D/cgpathaddpath |
| [close] | M/closesubpath() |
| [eq] | D/cgpathequaltopath |
| [Q] | Quartz 2D Programming Guide, "Paths", https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d/dq_paths/dq_paths.html |
| [OV] | Apple's Swift overlay, https://github.com/swiftlang/swift/blob/swift-5.2-RELEASE/stdlib/public/Darwin/CoreGraphics/CoreGraphics.swift |

[OV] is an old release of the code Apple shipped; it predicts an answer and does not prove it.

## Scope

The members named in the item's goal, and what a probe needs to see a path's elements:
`apply(info:function:)`, `applyWithBlock(_:)`, their two closure types, `CGPathElement` and
`CGPathElementType`.

Entries in `api-docs/CoreGraphics.json`:

- The element types, the closure types, `CGPath`, `CGMutablePath` and all members of these have
  `"area": "CoreGraphics/CGPath"`, the area that owns the types (ADR-0186). `CGPathFillRule` is under
  `CoreGraphics/BitmapContext`.
- The 22 members added here name a compile probe of this area; those entered before keep theirs in
  `CoreGraphics/BitmapContext`, and the derived paths theirs in `CoreGraphics/PathDerived`.
- `CGPath` and `CGMutablePath` are transcribed whole; [CGPathInventory.md](CGPathInventory.md) has the
  count and adds `typeID`.
- The pages of the element and closure types name platforms without a version, so `availability` is
  empty. `CGPathElementType.rawValue` has no page of its own and carries `requirementOf`.
- [ty] also lists `SendableMetatype`, left out as for the other enumerations.
- [P] and [M] list `Equatable` and `Hashable`, not `Sendable`.

Not in this area:

- `copy(using:)`, `copy(strokingWithWidth:...)`, `copy(dashingWithPhase:...)` and the operations from iOS 16:
  `CoreGraphics/PathDerived`.
- `typeID`: [CGPathInventory.md](CGPathInventory.md). The C functions:
  `docs/known-gaps/CoreGraphics/CGPath.md`.
- Painting and clipping: `CoreGraphics/BitmapContext` and the stroke areas.
- The text of a path (`String(describing:)`): no page describes it, and text that holds an address
  could not be compared.

## Documented behavior

Elements
- A path is a sequence of elements. Each has a type and points [el]: `moveToPoint` one (the
  destination), `addLineToPoint` one (the destination), `addQuadCurveToPoint` two (control, end),
  `addCurveToPoint` three (control, control, end), `closeSubpath` none [ty].
- `apply(info:function:)` calls the function once per element and hands it `info`; the function may
  look at the element and not change it [apply]. [block] has a declaration and no text.

Building
- `CGMutablePath()` makes a new path [new]. An empty path has no current point [Q].
- `move(to:)` ends the subpath in progress and starts one at the point, which becomes the current
  point [move] [cMove].
- `addLine`, `addQuadCurve` and `addCurve` go from the current point to the end point, which becomes
  the current point [line] [quad] [cubic]. The path must not be empty
  [cLine] [cQuad] [cCubic]; the pages do not say what happens if it is.
- `addLines(between:)` is a move to the first point and a line to each further one [lines].
- `addRect` is a closed subpath that starts at the bottom-left corner and runs counterclockwise
  [rect]; its corners come from the rectangle's minimum and maximum functions [cRect]. `addRects` is
  `addRect` for each [rects].
- `addEllipse` is a closed subpath of Bézier curves, centered in the rectangle, with the
  rectangle's width and height as axes [ell]. `addRoundedRect` is a closed subpath of a move, lines and
  arcs; each corner is a quarter of an ellipse described by the two corner arguments [rr].
  The pages call both clockwise.
- `closeSubpath()` adds a line to the start of the subpath and ends it. What is added next without
  a move begins a new subpath at that same start point [close].
- `addPath` appends the elements of the other path in order. The start point and current point are
  then those of the other path's last subpath [path].
- The three shape initializers build the same shapes as one path [iR] [iE] [iRR].

Arcs
- Angles are in radians from the positive x axis. An arc is stored as cubic curves. If the path has a
  subpath, a line joins the current point to the arc's start; if it is empty, a subpath starts there.
  The arc's end becomes the current point [arc] [rel].
- `clockwise` gives the direction before the transform [cArc]. A positive `delta` is counterclockwise,
  and the end angle is `startAngle + delta` [rel] [cRel].
- The tangent form touches the line from the current point to `tangent1End` and the line from there to
  `tangent2End`. A line is added only when the current point is not the arc's start [tan]. The path
  must not be empty [cTan].

Transforms
- A building method applies its transform to the new shape before adding it, the identity by default;
  for curves it is the control points that are transformed [iE] [cArc]. The initializers and
  `mutableCopy(using:)` take a pointer, and nil means no transform [iR] [copy].

Asking
- `isEmpty` is true when there is no element [empty]. `currentPoint` of an empty path is zero [cur].
- `boundingBox` is the smallest rectangle with all points, control points included; `boundingBoxOfPath`
  leaves the control points out. Both are the null rectangle for an empty path [bb] [bbp].
- `isRect(_:)` tells whether the path is a rectangle and, if it is, stores it through the
  pointer [isRect].
- `contains` is true where filling would paint under the rule, nonzero winding by default [cont].
  The transform applies to the point, not to the path [cont] [cCont].
  The simulator contradicts the first statement for some paths with several subpaths (below).

Copies and equality
- `copy()` and `mutableCopy()` give a new path; `mutableCopy(using:)` a transformed one [copy].
- Two paths are equal when they hold the same sequence of elements [eq].

## Already recorded for drawn paths

From `BitmapContext.md`, observed through pixels:

- Rectangles, ellipses and rounded rectangles all wind counterclockwise in y-up coordinates,
  against the pages for the last two (U25 there: `rect_initializer_absolute_winding`,
  `ellipse_initializer_absolute_winding`, `rounded_initializer_absolute_winding` and the three
  `mutable_*_absolute_winding`).
- The corner arguments are radii (`rounded_radii`), each limited on its own to half the side
  (`rounded_one_dimension_above_half`); negative radii gave square corners (`rounded_negative`).
- Lines without a current point were tried on a `CGContext` only (`line_without_point`), which says
  nothing certain about a `CGMutablePath`.

They do not show start points, element counts or coordinates; the units below ask for these.

## Recorded by the oracle

From the goldens in `conformance/goldens/CoreGraphics/CGPath/`, named in parentheses. A sentence that
begins "Reading:" is Nashi's inference from them, not a recording.

Elements and callbacks
- The raw values are 0 to 4 in the order move, line, quadratic, cubic, close. `init(rawValue:)` gives a
  value, not nil, for -1, 5 and `Int32.max` too, and keeps the number (`element_raw_values`).
- `apply(info:function:)` calls once per element; what the function writes through `info` arrives, and a
  nil `info` arrives as nil (`callback_info`).
- The block receives both points when forwarded through a non-escaping parameter
  (`block_forwarding`). The element initializer and subsequent assignment retain the supplied
  pointer, and the type and points can both be reassigned (`element_pointer_storage`).
- A non-capturing literal can be bound to `CGPathApplierFunction` and passed to `apply`
  (`compile_CGPath_apply_info_function`).

One move, and precision
- A path with one move is not empty, has that point as `currentPoint`, and both boxes are the
  zero-size rectangle at the point, not null (`single_move`).
- Coordinates are kept as doubles: 0.1, `1 + 2^-40` and 1e300 return with the same bits. A line to
  y = -0.0 is stored as +0.0 (`stored_precision`). Reading: the identity transform is computed, not
  skipped, since adding a zero translation turns -0.0 into +0.0.
- The sum of U38 gives 2^-54 in x, for `move` and for `mutableCopy(using:)`: the first product is not
  rounded (`transform_rounding_move`, `transform_rounding_copy`). The probes use the point (e, 1) and
  `c = -f`, which is the same sum as the one U38 states.

Moves, lines and curves (U4–U10)
- An empty path has zero current point and two null boxes (`empty_path`). Two direct moves retain
  only the last, including for the boxes (`consecutive_moves`). A move after a rectangle contributes
  to both boxes (`move_after_rectangle`).
- A line, quadratic or cubic on an empty path adds nothing (`line_without_move`,
  `quadratic_without_move`, `cubic_without_move`). Coincident endpoints and controls are retained
  (`line_coincident`, `quadratic_coincident`, `cubic_coincident`). Quadratics retain their own
  element type and their control and endpoint (`quadratic_element`).
- Zero points in `addLines` leave the path unchanged, one adds a move, and three add a move and
  two lines, both on a new path and after a subpath (`lines_none`, `lines_one`, `lines_three` and
  their `_after_subpath` variants). The supplied transform changes the new points but leaves the
  existing move intact (`lines_transformed`); the individual move, line and curve methods likewise
  transform their new points (`move_transformed`, `line_transformed`, `quadratic_transformed`,
  `cubic_transformed`).
- Non-finite moves and endpoints are discarded (`move_nan`, `move_infinity`, `line_nan`,
  `line_infinity`, `curve_nan_endpoint`, `curve_infinity_endpoint`, `quadratic_nan_endpoint`,
  `quadratic_infinity_endpoint`). A non-finite control is retained, even though the resulting
  curve has a finite endpoint. A NaN control becomes (NaN, NaN); an infinite x control becomes
  (+inf, NaN) with the default transform. For the recorded curves the path box contains only
  the two finite endpoints, and the control box has infinite width for the infinite controls
  and finite endpoint bounds for NaN controls. Containment is false at the sampled point
  (`curve_nan`, `curve_nan_control2`, `curve_infinity`, `curve_infinity_control2`,
  `quadratic_nan_control`, `quadratic_infinity_control`).

Closing (U11–U13)
- Closing an empty path does nothing. Closing a move alone adds a close, closing twice adds only
  one close, and a return line is retained before a close (`close_empty`, `close_move`,
  `close_twice`, `close_returned`). No additional explicit line is inserted and the current
  point returns to the subpath start (`close_triangle`).
- A line or arc after closing continues from that start without a new move. Closing again
  returns to the original start (`line_after_close`, `arc_after_close`, `reclose_after_line`,
  `reclose_after_arc`).

Rectangles (U14–U16)
- Both constructors begin at the minimum corner and emit three lines counterclockwise, then
  close. The current point is that corner (`rectangle_initializer_normal`,
  `rectangle_mutable_normal`). Negative sizes are standardized; zero sizes retain all five
  elements, including coincident points (both `rectangle_*_negative_width`, `_negative_height`,
  `_zero_width`, `_zero_height`, `_zero_both` families).
- The null rectangle initializer retains five elements with (+inf, +inf) points and null boxes.
  The mutable form retains NaN points and NaN-origin, zero-size boxes. Infinite rectangles
  have finite extreme coordinates ±8.988465674311579e307 and infinite-rectangle boxes
  (`rectangle_*_null`, `rectangle_*_infinite`).
- Rotation, shear, reflection and singular scale act on the original corners in order, rather
  than reconstructing an axis-aligned rectangle (`rectangle_*_rotated`, `_sheared`, `_reflected`,
  `_singular`). `addRects` builds successive closed subpaths, transforms each one, and leaves
  the path alone for an empty array (`rectangles_multiple`, `rectangles_transformed`,
  `rectangles_none`, `rectangles_none_after_move`).

Ellipses (U17–U19)
- Both builders emit a move at the rightmost point, four counterclockwise cubics returning to
  that point, and a close, against the direction stated in [ell]. The square of radius 1000
  has control offsets of 552.2847498 exactly in the recorded doubles
  (`ellipse_initializer_normal`, `ellipse_mutable_normal`, `ellipse_handle_precision`).
- Negative sizes use standardized extremes, and zero sizes preserve all four curves
  (`ellipse_*_negative_width`, `_negative_height`, `_zero_width`, `_zero_height`, `_zero_both`).
  Null and infinite ellipses behave like the rectangle cases above, with four cubics
  instead of three lines (`ellipse_*_null`, `ellipse_*_infinite`).
- The fractional ellipse's leftmost x is 0.09999999999999998 and bottom y is
  0.19999999999999996, but the path box has exactly the input rectangle's bits
  (`ellipse_fractional_extremes`).
- Reflection, rotation, shear and singular scale preserve the elements and transform their
  points to the recorded numerical precision (`ellipse_*_reflected`, `_rotated`, `_sheared`,
  `_singular`). The constructed rotated ellipse differs in low bits from mapping the
  untransformed elements individually through `CGPoint.applying`
  (`ellipse_rotation_control_points`).

Rounded rectangles (both constructions gave the same elements except for `.null`)
- Start at the middle of the right side, then counterclockwise in y-up coordinates: a line up to the
  corner, a cubic, and so on for four lines and four cubics, the last cubic ending at the bottom of the
  right side; then a close, which supplies the rest of that side. `currentPoint` afterwards is the start
  (`rounded_initializer_normal`, `rounded_mutable_normal`).
- The first corner's handles are 0.5522847498 of the radius, cut at ten decimals: for radii (20, 10) a
  control y has the bits of 55.522847498000004, where the exact constant would give 55.5228474983.
  Later corners carry rounding noise: x near zero reaches about 5.79e-15, and a coordinate
  near 20 is 20.000000000000007 (`rounded_initializer_normal`, which holds the bits).
- Each radius is limited on its own to half its side. At exactly half, the lines of length zero
  are kept (`rounded_*_half_width`, `rounded_*_half_both`, `rounded_*_excess_width`,
  `rounded_*_excess_both`).
- If both radii are zero, or either radius is zero or negative, the
  result is a plain rectangle: a move to the minimum corner, three lines counterclockwise, a close.
  `isRect` is true for it (`rounded_*_zero_both`, `rounded_*_zero_width`, `rounded_*_negative`,
  `rounded_*_zero_height`, `rounded_*_negative_height`). A
  rectangle of width zero with radii (5, 5) gives the same five elements, collapsed, and is still
  recognized (`rounded_*_empty`).
- `.null` gives those five elements too and `isRect` is true. With the initializer and no transform all
  points are (+inf, +inf) and both boxes are null; with `addRoundedRect` and its default transform all
  points are NaN, and the boxes have a NaN origin and size zero and are not null
  (`rounded_initializer_null`, `rounded_mutable_null`). This is the identity being computed again.
- A transform is applied to the points of the plain shape: scale (-2, 3) starts at the image of the
  right side's middle (`rounded_initializer_transformed`); a rotation by `.pi/6` likewise
  (`rounded_transformed`), where `boundingBox` is wider than `boundingBoxOfPath`.

`isRect` (U39–U41)
- On false the rectangle behind the pointer is left as it was. A nil pointer is accepted and gives the
  same answer (all `rounded_*` goldens that ask).
- True for rectangles from the builder, single `addRects`, appending a rectangle to an empty
  path, copies and mutable copies, including nil, identity, translation and positive scale
  transforms (`recognition_initializer`, `recognition_single_add_rects`,
  `recognition_append_rectangle`, `recognition_copy*`, `recognition_mutable_copy*`,
  `recognition_initializer_scale`, `recognition_initializer_translation`,
  `recognition_mutable_scale`, `recognition_mutable_translation`). The output is the standardized
  rectangle, even for negative size or zero width (`recognition_negative`,
  `recognition_zero_width`).
- False for hand-drawn rectangles regardless of the tested start corner, direction, closing
  or returning line, and for the extra side point, near corner, straight curve and three sides
  (`recognition_hand`, `recognition_other_start`, `recognition_clockwise`, `recognition_open`,
  `recognition_returned`, `recognition_returned_closed`, `recognition_extra_side_point`,
  `recognition_near_corner`, `recognition_straight_curve`, `recognition_three_sides`).
  Also false for reflection, a quarter turn made with `CGAffineTransform(rotationAngle: .pi / 2)`,
  or oblique rotation, empty or move-only paths,
  moves added before or after a rectangle, and doubled rectangles (`recognition_mirror`,
  `recognition_quarter`, `recognition_oblique`, `recognition_empty`, `recognition_move`,
  `recognition_move_before`, `recognition_move_after`, `recognition_double`).
- A mutable copy using the exact quarter-turn matrix with a = d = 0, b = 1, c = -1
  is recognized. Copying it through the exact inverse restores recognition, the input
  rectangle and equality with the original (`recognition_rotation_roundtrip`).
- With that exact quarter-turn matrix, both builders recognize the box (-60, 10, 40, 30),
  agree with the transformed copy and each other, and differ from both the plain rectangle and
  the hand-drawn transformed sequence (`recognition_exact_quarter_builders`). The exact half-turn
  copy is recognized with box (-40, -60, 30, 40), equals the transformed builder, and differs
  from the plain box and hand-drawn sequence (`recognition_exact_half_turn_copy`). The reflected
  copy is not recognized and leaves the output untouched. It still equals the reflected builder
  and differs from the equivalent hand-drawn path (`recognition_exact_reflection_copy`).
  A second copy through the same reflection restores recognition, the input rectangle
  (10, 20, 30, 40), equality with the original and hash agreement
  (`recognition_reflection_roundtrip`).

Arcs by angles (U23–U29)
- A 135-degree sweep has a quarter then a 45-degree cubic. An arc beginning at 45 degrees
  with a 90-degree sweep is a single cubic (`relative_sweep_10`, `arc_axis_crossing`).
  The exact bits of the quarter handle correspond to 0.5522847498
  times the radius, and the 30-degree first control y is 17.55366634498611 at radius 100
  (`relative_sweep_10`, `relative_sweep_9`).
- At radius 100, sweeps of π/2 + 1e-9 and π/2 + 1e-8 emit a single cubic ending
  exactly at (0, 100), with first control y = 55.228474979999994. Sweeps of
  π/2 + 1e-7 and π/2 + 1e-6 emit that same quarter cubic and a second small
  cubic ending at the requested angle (`relative_sweep_7`,
  `relative_quarter_above_1e8`, `relative_quarter_above_1e7`,
  `relative_quarter_above_1e6`). The small remainder is omitted at 1e-8 but
  retained at 1e-7. Even when omitted, the requested endpoint can be reflected
  in `currentPoint`: the 1e-8 case reports (-1e-6, 100), although the last
  reported element ends at (0, 100). These current-point coordinates are
  recorded to six decimal places. Adding a line to zero and closing uses the reported
  cubic endpoint for the geometric continuation: the two sampled points to the left
  of x = 0 at y = 50 are outside, and the point to its right is inside. Both bounds
  remain unchanged in the recorded bits (`relative_quarter_following_line`).
- Below π/2 by 1e-9, 1e-8, 1e-7 or 1e-6, all four sweeps emit one cubic
  ending at the requested angle, with a different handle from the exact
  quarter. Already at 1e-9 below, the first control y has bits
  `404b9d3eaabe4685` (55.22847494402689), and the endpoint x is
  1.000000143972711e-7 (`relative_sweep_8`, `relative_quarter_below_1e8`,
  `relative_quarter_below_1e7`, `relative_quarter_below_1e6`).
- For `addArc`, the sampled sweeps in the requested direction are retained, including multiple
  turns. Opposite sweeps wrap to the requested direction; +2π clockwise is a full clockwise
  circle while -2π counterclockwise gives zero. The respective cubic counts for false/true, by the probe
  indices 0 through 11, are (0,0), (1,4), (1,3), (2,3), (2,2), (3,1), (4,4),
  (3,1), (0,4), (5,3), (3,5), (8,0) (`angular_sweep_*`). In
  `angular_sweep_1_true`, `angular_sweep_2_true` and `angular_sweep_3_true`, the initial
  move at nominal angle zero has y = 100 times sin(2π) to the recorded bits.
  Reading: the clockwise wrapping adjusts the initial angle by a revolution.
  The full clockwise circle is what an empty path gets. Appended after a relative arc, the same
  turn from 0 to 2π adds the joining line and no curve
  (`conformance/regressions/CoreGraphics/s98.2.json`).
- Relative arcs preserve multiple turns: 2.5π gives five cubics and 6π gives twelve; ±2π
  give four, ±π/2 one, and zero none (`relative_sweep_0` through `relative_sweep_6`).
  The equivalent relative and absolute sweeps agree bit for bit for center (13, -7),
  radius 31, start π/7 and delta 3π/4 (`relative_absolute_arc_precision`).
- The start is added as a move on an empty path (even for zero sweep) or a joining line
  on an existing path, including when the current point equals the start or is 1e-9 away
  (`arc_join_*`, `relative_join_*`, `relative_sweep_0`).
- Zero radius retains a degenerate cubic, negative radius reverses the radial offsets,
  NaN and infinite radii retain NaN coordinates, NaN end angle or delta leaves only the
  initial move, and infinite end angle or delta leaves the empty path
  (`arc_radius_*`, `relative_radius_*`, `arc_angle_nan`, `arc_angle_infinite`,
  `relative_delta_nan`, `relative_delta_infinite`).
- Translation, scale and reflection transform the new arc points, retaining the existing
  move (`arc_transform_*`, `relative_transform_*`).

Arcs by tangents, from (0, 0) unless said otherwise
- The right-angle corner of U30 gives a line to (40, 0) and one cubic to (50, 10), with the handle
  constant 0.5522847498 again (control x 45.522847498) (`tangent_right_angle`). The right turn is its mirror
  image (`tangent_right_turn`).
- A turn of 135 degrees gives a quarter first, then a cubic for the remaining 45 (`tangent_acute`); a turn
  of 45 degrees gives one cubic. For current point (0, 0), tangents (50, 0) and
  (100, 50), and radius 10, the joining line ends at (45.85786437626905, 0).
  The recorded bits of the cubic's first control, second control and endpoint give
  (48.51002927466449, 1.6239826268154712e-16),
  (51.053568403654175, 1.0535684036541781), and
  (52.928932188134524, 2.9289321881345254), respectively
  (`tangent_obtuse`).
- The line is always added, even with length zero, when the current point is the arc's start
  (`tangent_already_tangent`), against [tan]. With radius 80 it runs backwards to (-30, 0)
  (`tangent_large_radius`).
- Three points on a line, going on or turning back, and `tangent2End` equal to `tangent1End`: only a
  line to `tangent1End` (`tangent_collinear_forward`, `tangent_collinear_reverse`,
  `tangent_second_coincident`).
- `tangent1End` equal to the current point: a line and a cubic, every point of both at the current point
  (`tangent_first_coincident`). Radius zero: a line to `tangent1End` and a cubic with every point there
  (`tangent_zero_radius`).
- Radius -10: the same construction with the sign kept, a line to (60, 0) and a cubic to (50, -10)
  (`tangent_negative_radius`).
- On an empty path nothing is added and the process goes on; that path is empty, its `currentPoint` is
  zero and both boxes are null (`tangent_empty`).
- The arc is made in the space before the transform, with the current point taken back through the
  inverse: the line of U34 ends at (140, 0) under the translation and at (80, 0) under scale (2, 1)
  (`tangent_transform_translation`, `tangent_transform_scale`). With scale (0, 1) and current point (0, 0)
  the process goes on: a line to (0, 0) and a cubic to (0, 10) (`tangent_transform_singular`).

Appending (U35–U36)
- Appending an empty path has no effect. Appending a lone move after a move retains both,
  unlike two direct moves; both boxes include both points (`append_empty`,
  `append_empty_to_empty`, `append_move`). When a trailing move precedes a whole appended
  subpath, the move is removed (`append_open`, `append_closed`, `append_mutation`,
  `append_transformed`); likewise a rectangle builder removes it
  (`recognition_move_before`, `rectangles_transformed`). Rectangle recognition in
  `recognition_move_before` still returns false.
- Appending an open path allows the next line to continue from the endpoint. After a closed
  appended rectangle a repeated close adds nothing and a line continues from the start
  (`append_open`, `append_closed`). Self-append duplicates the elements; transformed append
  transforms the points; changing the source leaves the receiver unchanged
  (`append_self`, `append_transformed`, `append_mutation`).

Boxes (U42–U44)
- The cubic and quadratic arches of U42 have control-box heights 100 and path-box heights
  75 and 50 respectively. The cubic with two extrema has path-box x = -28.8675134594813,
  width = 57.73502691896259 in the recorded doubles (`bounds_cubic_arch`,
  `bounds_quadratic_arch`, `bounds_cubic_two_extrema`).
- For the monotone cubic both boxes are (0, 0, 100, 100); for the straight quadratic
  overshoot the widths are 100 and 52.631579. In the second-subpath curve case the control
  height is 150 and path height 100 (`bounds_monotone`, `bounds_overshoot`,
  `bounds_second_subpath`).
- A quadratic written as a cubic keeps its extremum: for x and y controls 4, 266, 267.333..., 8
  the path box starts at 4 and has width bits `4068b029e71ec5ba`, against a control box of width
  263.333..., and the negated curve mirrors it (`bounds_cubic_raised_quadratic`, `_negated`).
- Cubics whose leading derivative coefficient is about 1e-12 to 1e-4 of the linear one keep the
  extremum near their middle; the goldens hold the path-box bits
  (`bounds_cubic_leading_ratio_1e12`, `_1e10`, `_1e8`, `_1e6`, `_1e4`).
- Both boxes include a final move, and a horizontal line has zero-height boxes
  (`bounds_final_move`, `bounds_horizontal_line`). The untransformed ellipse and rounded
  rectangle have the input box to sampled precision. The rotated rectangle has the
  axis-aligned box of its transformed corners (`ellipse_initializer_normal`,
  `rounded_initializer_normal`, `rectangle_initializer_rotated`).
- For the rotated ellipse the control box is the transformed rectangle's box, wider
  than the actual control points, while the path box is smaller
  (`ellipse_initializer_rotated`, `rectangle_initializer_rotated`).

Containment (U45–U50)
- All four corners and side midpoints of the rectangle are included under either rule
  and in either direction; points 1e-9 inside are included and outside excluded
  (`containment_boundary_clockwise`, `containment_boundary_counterclockwise`).
- For nested rectangles with the same direction and overlapping rectangles, the multiply
  covered interior is included by winding and excluded by even-odd. Opposite nested
  directions exclude the inner interior under both rules. The star's center is included
  only by winding, and its sampled arms by both (`containment_nested_same`,
  `containment_nested_opposite`, `containment_overlap`, `containment_star`).
- The open triangle includes its interior. A line contains sampled points on its segment
  and a lone move contains its sampled location. The empty path contains none of the
  tested points (`containment_open_triangle`, `containment_line`, `containment_move`,
  `containment_empty`).
- Along the circle's 45-degree direction the three radii up through 99.99 are included
  and those from 100.01 up excluded (`containment_circle`). The finer samples at
  radii 100 minus 1e-3, 1e-5 and 1e-7 are included, while radius 100 and each
  counterpart above it are excluded under both fill rules
  (`containment_circle_near_boundary`). The quadratic includes (50, 49.9),
  excludes (50, 50.1) and (50, 75) (`containment_quadratic`). Exact quadratic
  boundary points (25, 37.5) and (50, 50) are both included under either fill rule
  (`containment_quadratic_boundary`).
- Translation, scaling and rotation transform the point; the singular case excludes
  both sampled points (`containment_transform_translation`, `containment_transform_scale`,
  `containment_transform_rotation`, `containment_transform_singular`). Both rules exclude
  the tested non-finite points (`containment_nan`, `containment_infinite`).
- `contains` does not close every open subpath as a fill does. In the recorded cases an open
  subpath followed by a move gets no closing edge, under either rule, whether it is a line,
  a curve or an arc, or the subpath that continues after a close
  (`conformance/regressions/CoreGraphics/s9.json`, `s10.json`, `s11.json`, `s33.json`,
  `s51.json`, `s55.json`).
- The last subpath is closed to its own start, also after other open subpaths: a point left of
  the first of two shapes is inside, and one left of the second is outside, under both rules
  (`containment_two_open_triangles`, `containment_line_then_open_triangle`).
- With an open two-segment subpath before a rectangle, two points of the region it spans with its
  missing chord, one on the chord, are inside (`containment_earlier_open_chord`); the ray toward
  positive x meets one of its segments from both, so this agrees with the chord being no edge.
  A lone move before a later subpath contains its own point under both rules
  (`containment_earlier_lone_move`).
- Filling differs: `CGContext.fillPath` paints the inside of an earlier open triangle
  (`BitmapContext/fill_earlier_open_subpath`). SwiftUI's `Path.contains` also closes it
  (`SwiftUI/Shapes/path_contains_earlier_open`).
- Where an earlier subpath stays open, a point level with the end of one of its segments is
  treated as level with the segment's upper end in y, not its lower one
  (`conformance/regressions/CoreGraphics/s83.json`, `s135.json`, `s254.json`, `s850.json`).
  On closed subpaths the two readings give the same answer off the boundary.

Arcs in fuzz cases
- A tangent arc whose turn exceeds a quarter by rounding only is one cubic, with no
  zero-length second one (`conformance/regressions/CoreGraphics/s130.json`, `s626.json`).
- A full circle added by `addArc` to an empty path under a shear reports as `boundingBox` the
  box of the transformed rectangle around the untransformed circle, wider than its transformed
  control points; `boundingBoxOfPath` stays tight (`conformance/regressions/CoreGraphics/s98.json`).
  With a line and a rectangle after an arc, the box is that of the points (`s159.json`).
- A quarter arc alone under a rotation or a shear reports the box of its transformed control
  points, not a transformed box (`relative_box_rotated_quarter`, `relative_box_sheared_quarter`).
  So does a sheared full circle that follows a move (`arc_box_sheared_after_move`).
- Under the same shear a lone arc of three quarter turns, one of two turns and one full turn
  from π/3 report the box of their transformed control points too
  (`relative_box_sheared_three_quarters`, `relative_box_sheared_double_turn`,
  `arc_box_sheared_offset_turn`).
- A full turn alone reports the transformed box when `addArc` is given the angles 0 and 2π:
  counterclockwise (`arc_box_sheared_zero_turn`) and clockwise (`s98.json`). Turns given as
  starting at π/2, π or 2π report the box of their points (`arc_box_sheared_quarter_start_turn`,
  `arc_box_sheared_half_start_turn`, `arc_box_sheared_later_start_turn`).
  `addRelativeArc` with a delta of 2π or -2π from angle 0 reports the box of its points too
  (`relative_box_sheared_forward_turn`, `relative_box_sheared_backward_turn`).
  After a move, a line or a closed rectangle too, only the joining line is added and the current
  point is the arc's start (`clockwise_turn_after_move`, `clockwise_turn_after_line`,
  `clockwise_turn_after_rectangle`). `CGContext.addArc` after a move does the same
  (`BitmapContext/context_clockwise_turn_after_move`).
  About a center off the origin, a full turn under a rotation reports the transformed box
  (`arc_box_rotated_turn`), and so does a sheared one after a close (`arc_box_sheared_turn_closed`)
  and after `mutableCopy(using:)` with a translation, moved with it (`arc_box_sheared_turn_copy`).
  A clockwise turn from 0 to -2π and a full turn that a line follows report the box of their points
  (`arc_box_sheared_negative_turn`, `arc_box_sheared_turn_line`).
  A copy under a scale (2, 3) keeps the box too, scaled with it (`arc_box_sheared_turn_scaled`).
  Awaiting the oracle: how the box follows a copy under a rotation by π/6 and under the same
  shear again (`arc_box_sheared_turn_rotated`, `arc_box_sheared_turn_resheared`).
- A tangent arc that turns more than a quarter by 1e-12 or 1e-9 is one cubic, and by 1e-7 or 1e-4
  two (`tangent_excess_1e12`, `tangent_excess_1e9`, `tangent_excess_1e7`, `tangent_excess_1e4`).
- The two ends of an earlier open quadratic follow the upper-end reading: a point level with its
  lower end is outside, one level with its upper end inside (`containment_earlier_quadratic_levels`).

Copies (U51–U53)
- All six combinations of empty, immutable and mutable paths with `copy()` and
  `mutableCopy()` gave a non-nil equal path with the same elements and distinct object
  identity (`copy_empty_*`, `copy_immutable_*`, `copy_mutable_*`).
- Mutating an original leaves its copy unchanged. A mutable copy continues from the
  stored endpoint, closes to the original start and changes independently
  (`copy_original_mutation`, `mutable_copy_independence`).
- The transformed mutable copy rotates the ellipse, preserves all elements under
  singular scale, preserves the ellipse under nil, leaves an empty path empty, and
  continues a closed rectangle with a line and no move
  (`mutable_copy_rotation`, `mutable_copy_singular`, `mutable_copy_nil`,
  `mutable_copy_empty`, `mutable_copy_closed`).

Equality (hashes agreed in every pair found equal)
- Equal: two rectangles from the initializer; the initializer against `addRect`; nil against a pointer to
  the identity; two empty paths (`equality_same_initializer`, `equality_mutable_rectangle`,
  `identity_pointer`, `equality_empty`).
- Separately constructed paths with identical finite elements are equal and their hashes
  agree for a hand-drawn closed rectangle, a line, a rectangle with its first side drawn
  as a quadratic, and a cubic (`equality_same_hand_rectangle`, `equality_same_line`,
  `equality_same_quadratic`, `equality_same_cubic`).
- Ellipses built twice by the initializer, twice by the mutable builder, and once by
  each are equal with agreeing hashes (`equality_same_ellipse_initializer`,
  `equality_same_ellipse_mutable`, `equality_ellipse_initializer_mutable`). The same
  three comparisons for rounded rectangles also give equal paths with agreeing hashes
  (`equality_same_rounded_rectangle_initializer`, `equality_same_rounded_rectangle_mutable`,
  `equality_rounded_rectangle_initializer_mutable`).
- Both `copy()` and `mutableCopy()` of a hand-drawn rectangle and of an ellipse return
  non-nil paths equal to their originals, with agreeing hashes
  (`equality_hand_rectangle_copy`, `equality_hand_rectangle_mutable_copy`,
  `equality_ellipse_copy`, `equality_ellipse_mutable_copy`).
- Not equal: the initializer's rectangle against a move, three lines and a close drawn by hand from its
  minimum corner (`equality_hand_rectangle`). Both constructions report the same element kinds
  in the same order, starting at the minimum corner (`rectangle_initializer_normal`,
  `recognition_hand`). The hand-drawn rectangle is also not recognized by `isRect`.
  Reading: equality depends on construction information beyond the reported elements, against [eq].
  This distinction survives appending an identical open move-and-line subpath to the generated
  and hand-drawn rectangles: the two paths still compare unequal
  (`equality_rectangle_second_subpath`). When the second subpath is another closed rectangle,
  all six builder and hand-drawn combinations compare equal with agreeing hashes
  (`recognition_mixed_rectangles`). Appending an identical triangle with two lines to both the
  generated and hand-drawn rectangles restores equality even while the triangle is open,
  and closing it preserves equality (`equality_rectangle_triangle_subpath`). The same
  answers hold after a single quadratic in the second subpath
  (`equality_rectangle_quadratic_subpath`).
- Not equal: a rectangle turned by π/6, through either builder or a transformed mutable copy,
  against its own reported points drawn by hand. None of the three is recognized by `isRect`
  (`equality_oblique_rectangle`). The same holds under the shear (a 1, b 0, c 0.5, d 1)
  (`equality_sheared_rectangle`).
- A builder rectangle copied through a π/6 rotation and then its inverse is not recognized and
  differs from the original; the restored coordinates are not exactly the original ones
  (`recognition_oblique_roundtrip`).
- Not equal: another start corner, the other direction, no close, one more final move, a straight
  curve for a line (`equality_start`, `equality_direction`, `equality_open`, `equality_final_move`,
  `equality_straight_curve`).
- There is no tolerance: a coordinate one step, 1e-12, 1e-9, 1e-6 or 1e-3 apart makes the paths differ
  (`equality_adjacent`, `equality_tiny`, `equality_nano`, `equality_micro`, `equality_milli`).
- A move to x = 0.0 equals one to x = -0.0 (`equality_signed_zero`). This does not show how unlike zeros
  compare, since `stored_precision` shows -0.0 being stored as +0.0.
- A copy equal to its original counts once in a set beside it, and no longer equals it after the original
  gets another move (`equality_set_mutation`).
- Two cubics with otherwise identical elements containing a NaN control compare unequal,
  but a path compares equal to itself (`equality_nan`).
- Reading: the finite same-construction and copy comparisons are controls for the false
  answers. Equality of independently built finite paths ties the false comparisons to
  the differing construction, element kind or order, coordinate, or closure of the path.
  In particular, the finite cubic control at (2, 2) in `equality_same_cubic` gives equality,
  while replacing its x with NaN in both paths in `equality_nan` gives inequality.

## Candidate rules

To compare the recordings with; none is an oracle answer.

- For non-quarter cubics, the mathematical tangent handle length is
  `(4/3) * tan(a/4) * r`. Exact arithmetic and rounding for general sweeps remain to be
  inferred from the recorded bits. A canonical unit arc mapped through scaled sine and cosine
  axes using a fused sum accounts for the element bits of `arc_axis_crossing` and
  `relative_absolute_arc_precision`. Computing the residual cubic's endpoint using the full
  sweep also accounts for the bits in `relative_quarter_above_1e7` and
  `relative_quarter_above_1e6`. The recorded quarter constant for ellipses, arcs and
  rounded rectangles is 0.5522847498. For the sampled positive sweeps, generate
  whole quarters before a remainder, and omit a sufficiently small positive
  remainder from the reported elements while preserving the requested current
  point. The observed cutoff lies between 1e-8 and 1e-7 radians. Sweeps below
  a quarter use a non-quarter cubic even 1e-9 below it.
- Extremes of a curve: where the derivative of a coordinate is zero inside the segment.
  The power form `((a t + b) t + c) t + d` with `c = 3 (p1 - p0)`, `b = 3 (p2 - p1) - c` and
  `a = p3 - p0 - c - b`, the derivative's roots as `q / A` and `C / q`, and fused evaluation of both
  coordinates at every root account for the path-box bits of the cubics recorded here, among them
  `bounds_cubic_two_extrema`, the raised quadratics and the `bounds_cubic_leading_ratio_*` family.
- Tangent arcs can place their cubic controls relative to their individual tangent endpoints.
  The quarter handle constant and the half-angle expression for partial sweeps account for the
  recorded control bits of `tangent_right_angle` and `tangent_obtuse`. Normalizing a rounded
  rectangle to unit corner radii, constructing these tangent arcs, and scaling the results back
  accounts for the coordinate rounding in `rounded_initializer_normal` and `rounded_mutable_normal`.
- Rectangle recognition can be preserved by an exact orientation-preserving axis exchange
  when copying a builder rectangle. The two-rectangle equality comparison is consistent
  with discarding construction distinctions when a second subpath has enough elements to
  enclose an area, even if it has not been closed. Reflection preserves construction
  information for equality but disables recognition while its orientation is negative.
  Two exact reflections restore recognition (`recognition_reflection_roundtrip`).
  Oblique rotation and shear also preserve it for equality (`equality_oblique_rectangle`,
  `equality_sheared_rectangle`).
- The constructed ellipse can use a unit-circle template whose center is computed from the
  transformed minimum corner and the transformed half extents. This explains why
  `ellipse_rotation_control_points` distinguishes construction from a pointwise transform.
- Containment: open subpaths count as closed, as they do in a fill.
  The circle result at 45 degrees is consistent with the cubic midpoint
  lying slightly inside the nominal radius when using the recorded truncated
  quarter handle constant. The samples constrain containment at that angle.

## How to record

- Record elements as a list of type name and points, in order, for every construction below. Never read
  `points` of a `closeSubpath` element, nor any element after the callback returned.
- With them record `isEmpty`, `currentPoint` and the two boxes where the unit concerns them. Record bits
  under a key of their own, only where a unit asks for them.
- `CGRect.null` and `.infinite` are recorded as `isNull` and `isInfinite` beside the numbers.
- Every input marked (own probe) may end the process, so nothing else belongs in that probe. If it
  does end it, the memo records only that and the precondition.
- Hash values are never recorded, only whether two agree.

## Unspecified: confirm with a probe

The questions retain their numbers for probe references. The recordings cover U1–U57
for the sampled cases, including the U23–U24 near-quarter sweeps, U30 tangent control
bits, U48 near-boundary containment samples and U54 finite equality controls. These observations constrain the
general rules to the recorded precision and inputs.

Declarations
- U1. `apply(info:function:)`: the noncapturing literal in
  `compile_CGPath_apply_info_function` compiles, and `callback_info` records the two info-pointer
  cases, with nil preserved. Whether a literal that captures a local compiles is unobserved.
  `block_forwarding` accepts a non-escaping parameter and records both points through it.
- U2. Raw values of the five element types, and whether `init(rawValue:)` gives nil or a value for 5, -1
  and `Int32.max`. The declared raw type is `Int32`: bind it.
- U3. `CGPathElement(type:points:)` keeps the pointer it is given: compare addresses and read the points
  back; assign to `type` and `points`.

Moves, lines, curves
- U4. A path with one move only: `isEmpty`, the elements, `currentPoint`, both boxes (null, or a zero-size
  rectangle at the point). Two moves in a row: both elements, or only the last. A move after a closed
  rectangle: does the lone final move enter `boundingBox` and `boundingBoxOfPath`?
- U5. `addLine`, `addQuadCurve`, `addCurve` on an empty path (own probe each): nothing is added, or a move
  is supplied (at zero, or at the given point), or the process ends.
- U6. A line to the current point, and a curve whose points all coincide: kept or dropped.
- U7. `addLines(between:)` with no point, one point, and three points, on an empty path and after another
  subpath. No point: unchanged, or the process ends (own probe).
- U8. Quadratic curves come back as `addQuadCurveToPoint`, or raised to cubics. Use start (0, 0), control
  (30, 60), end (90, 0): as a cubic the controls would be (20, 40) and (50, 40).
- U9. Stored precision: points with 0.1, `1 + 2^-40`, 1e300 and -0.0, with bits.
- U10. NaN and infinite coordinates in a move, line and curve (own probe each): kept, dropped, or the
  process ends; then both boxes, `contains` and `isEmpty`. Test each cubic control and endpoint,
  and the quadratic control and endpoint separately with each non-finite value.

Closing
- U11. `closeSubpath()` on an empty path (own probe), after a move only, twice in a row, and after a line that
  returned to the start: number of close elements, and whether a line is made explicit.
- U12. `currentPoint` after a close: the subpath's start, or the last end point. Use
  (10, 10), (50, 10), (50, 40).
- U13. A line after a close: does the sequence show a move to the old start, or only the line?
  Then close again: to which point `currentPoint` returns. The same with an arc after a close (is its
  joining line from the old start?).

Rectangles
- U14. Start corner, direction and element count (three lines and a close, or four lines) of
  `CGPath(rect:transform:)`, `addRect` and each of `addRects`, for (10, 20, 30, 40). `currentPoint` after.
- U15. A negative width or height: corners as for the standardized rectangle, or as given. Zero width, zero
  height, and both zero: elements kept or nothing added. `.null` and `.infinite` (own probe each), for the
  initializer, `addRect`, and the ellipse. `addRects([])` on an empty path and after a move.
- U16. Under rotation by `.pi/6`: the four corners transformed, or the box around them. Under scale
  (-1, 1): the first corner is still the image of the minimum corner, or the new minimum.

Ellipses
- U17. Number of curves, start point (rightmost, or another extreme) and direction for (0, 0, 200, 100), in
  both constructions. The handle constant, with bits: the square (-1000, -1000, 2000, 2000) gives it
  times 1000. Are the extreme points exact for a rectangle such as (0.1, 0.2, 0.7, 1.1)?
- U18. Width zero, height zero, both zero, and negative sizes: what elements are there.
- U19. Under a rotation and a shear: the controls of the plain ellipse transformed, as documented. Compare
  with the same points sent through `applying`, with bits for one rotation.

Rounded rectangles
- U20. Start point, order of lines and curves, and count, for (0, 0, 100, 60) with radii (20, 10), in
  both constructions. Are the corner handles the ellipse's constant?
- U21. Radii of exactly half a side, one and both: are the lines of length zero kept? Radii above half
  (own probe each, one dimension and both): limited as in the drawn case, or the process ends.
- U22. Radii zero, one of the two zero, and negative (own probe): the elements of a plain rectangle (does
  `isRect` hold?), or degenerate curves. An empty rectangle and `.null` with radii (5, 5) (own probe each).

Arcs by angles
- U23. How a sweep is divided: center (0, 0), radius 100, from 0 by `.pi/6`, `.pi/2`, `0.75 * .pi`, `.pi`,
  `1.5 * .pi`, `2 * .pi`. Equal parts and "quarters, then the rest" differ at `0.75 * .pi`
  (a joint at 67.5 or at 90 degrees). From `.pi/4` by `.pi/2`: one curve, or a joint at the axis.
  Relative sweeps π/2 ± 1e-9, ± 1e-8, ± 1e-7 and ± 1e-6 are recorded with counts and
  bits in `relative_sweep_7`, `relative_sweep_8` and `relative_quarter_*`.
  Positive remainders of 1e-9 and 1e-8 are omitted from the elements, whereas 1e-7
  and 1e-6 add another cubic. The current point still reflects the requested sweep
  in the 1e-8 case. In `relative_quarter_following_line`, continue that arc with a line to
  (0, 0) and close. At y = 50 the line would lie at x = 0 using the last cubic endpoint,
  or near x = -5e-7 using the reported current point. Record containment at x = -7.5e-7,
  -2.5e-7 and 2.5e-7 under both rules, along with the control and path boxes and their bits.
  The samples at x = -7.5e-7 and -2.5e-7 are outside while x = 2.5e-7 is inside under both
  rules. Both boxes remain (0, 0, 100, 100) in the recorded bits. Reading: the line continues
  from the listed cubic endpoint, even though currentPoint was the requested endpoint
  (`relative_quarter_following_line`).
- U24. Handle length for `.pi/6` and for 67.5 or 90 degrees, with bits, against the candidate formula.
  End points with bits: against `cos` and `sin` of the angle times the radius plus the center.
  The recorded quarter handle and the 30-degree case are in `relative_sweep_10`
  and `relative_sweep_9`; the below-quarter cases of U23 use a different handle
  even at 1e-9 below the quarter.
- U25. Which sweep `addArc` takes. For both values of `clockwise`: end minus start of 0, `.pi/2`, `-.pi/2`,
  `2 * .pi`, `-2 * .pi`, `2.5 * .pi`, `-2.5 * .pi`, `4 * .pi`. Each case separates "reduced to one turn"
  (a quarter for 2.5) from "as given" (five quarters), and shows whether a whole turn against the
  direction is empty or full.
- U26. `addRelativeArc` with `delta` of 0, `.pi/2`, `-.pi/2`, `2 * .pi`, `-2 * .pi`, `2.5 * .pi` and `6 * .pi`:
  one turn at most, or all turns. Same bits as `addArc` with the same end?
- U27. The joining line: current point away from the start; equal to it (is a line of length zero added?);
  apart by 1e-9; and an empty path (a move). An arc of zero sweep: what does it leave on an empty path?
- U28. Radius zero, and negative (own probe): a point, the arc on the other side, nothing, or the process ends.
  NaN and infinite angles or radius (own probe each).
- U29. With translation (100, 50), scale (2, 1) and scale (-1, 1): the curves transformed, and the joining
  line starting at the stored current point without transforming it.

Arcs by tangents
- U30. A right-angle corner: current (0, 0), tangents (50, 0) and (50, 50), radius 10: the line ends at
  (40, 0) and the arc at (50, 10). One curve? Which handles? Then an acute (45 degrees) and an obtuse (135)
  corner, and a right turn as well as a left turn. The quarter handle is recorded
  in `tangent_right_angle`; the 45-degree cubic's controls and endpoint are recorded
  as bits in `tangent_obtuse` and given under "Recorded by the oracle".
- U31. Current point exactly at the arc's start (40, 0): no line. Radius 80 in the corner of U30, which puts
  the start behind the current point at (-30, 0): line backwards, or limited.
- U32. Degenerate input, one per probe: three points on a line going on, and turning back; `tangent1End`
  equal to the current point; `tangent2End` equal to `tangent1End`; radius zero; radius negative. For each:
  a line to `tangent1End`, nothing, or something else.
- U33. On an empty path (own probe).
- U34. The space of the current point under a transform. Current (100, 0), translation (100, 0), tangents
  (50, 0) and (50, 50), radius 10. If the stored point is used untransformed, the line ends at (160, 0);
  if it is taken back through the inverse, at (140, 0). Second case, current (0, 0), scale (2, 1),
  tangents (50, 0) and (50, 50), radius 10: the line ends at (80, 0) if the arc is made first and then
  transformed, at (90, 0) if the tangents are transformed first. Third, scale (0, 1) (own probe).

Appending
- U35. `addPath` of an empty path, to an empty and to a non-empty one; of a path that ends with a move; of an
  open one, then a line (continues from its end). Of a closed one, then `closeSubpath()` and a line: from
  which start. Of the path itself (own probe): its elements twice. With a transform.
- U36. Changing the appended path afterwards leaves the receiver as it was.

Transforms
- U37. Nil pointer, pointer to the identity, and no argument give the same elements. A singular transform
  (scale 0 on x): the points collapse but the elements stay?
- U38. Rounding: the point (e, f) with `e = 1 + 2^-27`, `f = 1 + 2^-26` under a transform with `a = e`,
  `c = -1` gives x = 0 when each product is rounded and 2^-54 when the first one is exact
  (`CGAffineTransform.md`, U9). Record bits for `move` and for
  `mutableCopy(using:)`.

Rectangles recognized
- U39. `isRect` for: the initializer and `addRect`; four points by hand with a close; the same without a close;
  five points back to the start, with and without a close; clockwise; starting at another corner.
  Then a rotation by `.pi/2`, by `.pi/6`, and a scale of (-1, 1); three sides only; a fifth point on one
  side; a side drawn as a straight curve; a corner off by 1e-9. Test recognition after `copy()`,
  `mutableCopy()`, `mutableCopy(using:)` (nil, identity, translation and positive scale),
  `addPath` into an empty path, `addRects` with one rectangle, and both rectangle builders
  with translation and positive scale. Compare with the corresponding plain rectangle too.
  `recognition_rotation_roundtrip` copies a builder rectangle through exact quarter-turn
  and inverse matrices, then tests recognition and equality against the original. The
  exact matrices restore the original coordinates, distinguishing whether construction
  information survives the two copies. Both copies are recognized as rectangles; the restored
  rectangle is (10, 20, 30, 40), compares equal to the original, and has agreeing hashes.
  The approximate quarter-turn constructor in `recognition_quarter` differs: isRect is false.
  `recognition_exact_quarter_builders` passes the same exact quarter-turn matrix directly to
  the rectangle initializer and mutable builder, recording recognition, output rectangles,
  and equality against each other, the transformed copy, the plain transformed rectangle,
  and a hand-drawn rectangle in transformed element order.
  `recognition_exact_half_turn_copy` and `recognition_exact_reflection_copy` use diagonal
  matrices (-1, -1) and (-1, 1) in mutable copies. Each records recognition and its output
  rectangle, and equality with the same transform passed to the initializer and with the
  plain transformed rectangle and the hand-drawn transformed element sequence.
  The exact quarter-turn builders and half-turn copy are recognized with standardized boxes
  and agree with their corresponding transformed copies or builders. None equals the plain
  or hand-drawn comparison. The reflected copy is not recognized, leaves the output
  untouched, and retains the distinction from the hand-drawn path.
  `recognition_reflection_roundtrip` applies the same exact reflection matrix (-1, 1)
  twice through transformed mutable copies. It records recognition after each reflection,
  the restored output rectangle, equality with the original, and hash agreement when equal.
  The first copy is not recognized. The second is recognized with the original rectangle
  (10, 20, 30, 40), compares equal to the original, and has an agreeing hash.
- U40. The same for a zero-width rectangle, an empty path, a move only, a rectangle with a lone move before
  or after it, and two equal rectangles.
- U41. The stored rectangle is standardized? (Negative size, other start corner.) Is it left alone when the
  answer is false? Fill it with (1, 2, 3, 4) first. A nil pointer.

Boxes
- U42. Cubic from (0, 0), controls (0, 100) and (100, 100), end (100, 0): `boundingBox` has height 100;
  `boundingBoxOfPath` 75. Quadratic (0, 0), (50, 100), (100, 0): 100 and 50. Cubic (0, 0), (100, 0),
  (-100, 100), (0, 100): x from -28.867513459481287 to 28.867513459481287; record bits, which show an exact
  solution or a subdivision.
- U43. A curve with no extreme inside, a straight curve with a control beyond its end, and a curve in the
  second subpath. Ellipse and rounded rectangle: is `boundingBoxOfPath` the given rectangle exactly?
  A quadratic written as a cubic leaves only rounding noise, or zero, in the leading
  coefficient of each coordinate's derivative, depending on the order of the arithmetic.
  `bounds_cubic_raised_quadratic` uses move (4, 4), end (8, 8) and the raised control 397 on
  both axes, and `_negated` negates every point. Both record both boxes and their bits, so
  that a lost or misplaced extremum of the path box shows against the control box.
  `bounds_cubic_leading_ratio_1e12`, `_1e10`, `_1e8`, `_1e6` and `_1e4` move the second
  control of the same quadratic by about 174 times that ratio, up on x and down on y, so the
  leading coefficient takes both signs at about that ratio to the linear one. The bits of the
  path box tell apart the ways of finding the root as the ratio shrinks, where they differ.
- U44. Boxes of a line (zero height), of a path whose last subpath is a move, and of a rotated rectangle.

Containment
- U45. Boundary of the rectangle (0, 0, 10, 10): the four corners and the middles of the four sides, for a
  counterclockwise and a clockwise path, under both rules. Also 1e-9 inside and outside each side.
- U46. Two nested rectangles with the same and with opposite directions, two overlapping ones, and a
  five-pointed star drawn in one stroke: the center and the arms, under both rules.
- U47. An open triangle (closed for the test or not), a line only, a move only, an empty path.
- U48. Curves: the circle of radius 100, along 45 degrees at radii 99, 99.9, 99.99, 100.01, 100.1 and 101;
  and the bulge of the quadratic of U42 at (50, 49.9), (50, 50.1) and (50, 75). How finely is the curve
  followed? The finer circle samples at radii 100 ± 1e-3, ± 1e-5 and ± 1e-7,
  and exactly 100, are recorded under both rules in `containment_circle_near_boundary`.
  All three below-radius samples are inside and all four at or above radius 100
  are outside. The public probe `containment_quadratic_boundary` records containment under both
  rules at the exact quadratic boundary points (25, 37.5) and (50, 50). Both points are included
  under both rules.
  `containment_cubic_boundary` records containment under both rules at (15.625, 56.25),
  (50, 75), and (84.375, 56.25), the exact values of the cubic arch of U42 at parameters
  1/4, 1/2, and 3/4. Each coordinate is exactly representable in binary. The same points
  are tested on the reversed curve to distinguish direction-dependent boundary behavior.
  All three points are included under both rules on both curves (`containment_cubic_boundary`).
- U49. The transform: the path (100, 0, 10, 10), point (5, 5), translation (100, 0): true if the point
  moves. A scale and rotation; a singular transform.
- U50. A point with NaN or infinity.

Copies
- U51. `copy()` and `mutableCopy()` of an immutable, a mutable and an empty path: non-nil, equal, same
  elements. Is `copy()` of an immutable path the same object (`===`)? Of a mutable one another object?
- U52. After `copy()`, changing the original does not show in the copy; after `mutableCopy()`, neither way.
  Does the mutable copy continue from the current point and subpath start (add a line, then close)?
- U53. `mutableCopy(using:)` with nil, a rotation and a singular transform; of an ellipse; of an empty path;
  and of a closed path, then a line.

Equality
- U54. Equal: the same construction twice; `CGPath(rect:transform:)` against `addRect` against the same
  elements by hand; a mutable against an immutable path; two empty ones; and `hashValue` agreeing
  for each equal pair. Compare separately built hand-drawn rectangles, lines, quadratics and
  cubics with finite coordinates. Use the hand-drawn rectangle and quadratic constructions of
  U55 and the finite counterpart of the NaN cubic in U56 as controls. Compare two ellipse or
  rounded rectangle initializers, two mutable builders, and an initializer against its mutable
  builder. Compare `copy()` and `mutableCopy()` of a hand-drawn rectangle and an ellipse with
  their originals. Record hash agreement for every equal pair. All fourteen additional
  comparisons are equal with agreeing hashes, as recorded under "Equality" above.
  The public probe `equality_rectangle_second_subpath` compares a mutable rectangle builder
  with the equivalent hand-drawn rectangle after both receive the same move and line in a
  second subpath. It records inequality, with the hash agreement flag true.
  `recognition_mixed_rectangles` compares six paths with the same two rectangle element
  sequences, differing only in which subpaths are builder-generated and which are
  drawn by hand, and whether they were appended or constructed directly. It records
  recognition and the pairwise equality and hash agreement among equal pairs, distinguishing
  whether construction information is retained at each subpath position after appending.
  Every pair compares equal and has agreeing hashes, and none is recognized as a rectangle.
  Thus the construction distinction of `equality_rectangle_second_subpath` does not persist
  for the two completed rectangle subpaths in `recognition_mixed_rectangles`.
  `equality_rectangle_triangle_subpath` compares a generated rectangle (10, 20, 30, 40)
  with its hand-drawn equivalent before and after appending a triangle at (60, 70),
  (80, 70), (70, 85), first open and then closed. Equality and hash agreement for equal
  pairs distinguish whether closing any second contour removes the construction distinction.
  The paths compare unequal before appending, equal after adding the open triangle, and
  equal after closing it. Hashes also agree at both equal comparisons.
  `equality_rectangle_quadratic_subpath` uses the same generated and hand-drawn
  rectangles but adds a single quadratic from (60, 70) to (80, 70) with control (70, 85).
  Equality and hash agreement for equal pairs before and after closing the second
  subpath distinguish the single curved contour from the two-line triangle.
  The paths compare unequal before appending, equal after adding the open quadratic,
  and equal after closing it. Hashes agree at both equal comparisons.
  `equality_oblique_rectangle` rotates a builder rectangle by π/6 using each
  rectangle builder and a transformed mutable copy. For each path it reads the exact
  transformed coordinates through the public element callback and redraws the four
  corners by hand, preserving their order and closure. It records recognition, equality
  with that hand-drawn path, and hash agreement when equal. Reading the coordinates
  from each transformed path avoids differences caused by independent arithmetic.
  None of the three paths is recognized or equals its hand-drawn counterpart
  (`equality_oblique_rectangle`).
  `equality_sheared_rectangle` does the same under the shear (a 1, b 0, c 0.5, d 1), and
  also records the output rectangle. `recognition_oblique_roundtrip` copies a builder rectangle
  through a π/6 rotation and then through its `inverted()` matrix, recording recognition,
  equality with the original, hash agreement, and whether the restored coordinates are exactly
  the original ones. The sheared paths are neither recognized nor equal to their hand-drawn
  counterparts, and leave the output rectangle alone. After the round trip the path is not
  recognized and differs from the original, and its coordinates are not exactly the original ones.
- U55. Different: start corner, direction, closed or not, one extra final move, line against straight curve.
- U56. Tolerance: one coordinate apart by one step, by 1e-12, 1e-9, 1e-6 and 1e-3; `0.0` against `-0.0`;
  NaN against NaN in two paths, and in one path compared with itself. Use a cubic with a NaN
  first control after a finite move, and record both element sequences: the `move_nan` golden
  shows a non-finite move is dropped, so comparing two such moves only compares empty paths.
- U57. A path compared before and after it is changed, and used as a key of a set beside an equal copy.

## Ended the process

- `CGMutablePath.addArc(center:radius:startAngle:endAngle:clockwise:)` with center (-37, 32),
  radius 4, `startAngle` -20π/12, `endAngle` 4π/12 and `clockwise` true, on an empty path and on a
  path holding only a move, stops the oracle host at the assertion `start >= end`. The differential fuzz run met the same assertion in seeds 238 and 804.
- No general precondition can be given: the crash is observed for these operands only. A clockwise
  turn from 0 to 2π returns (`clockwise_turn_after_move`).
- Nearest inputs: the same arc ending at 3π/12 (`upward_short_turn_clockwise`, recorded) and the
  same operands counterclockwise (`upward_turn_counterclockwise`, recorded with four cubics).
- Nashi draws the full circle onto an empty path and the joining line otherwise, and the fuzz
  generator makes no such arc.

## Not probed

- Changing a path from within its own `apply`, and reading an element's points after the callback:
  nothing documents either, and the answer could depend on memory.
- Use from several threads.
- Equality of a builder rectangle under a singular transform with its reported points drawn by
  hand: Nashi keeps them distinct, as under the oblique rotation. Comparing them, as
  `equality_sheared_rectangle` does, would settle it.
- A path reached through `as? CGMutablePath`: the cast between such types is decided by the compiler.
- The box of a full turn after `mutableCopy(using:)` with a shear or a rotation: Nashi takes the
  points. A sheared full turn copied under a rotation and under another shear would settle it.

## Holdout coverage

The alternate inputs exercise moves and consecutive moves, lines and curves,
closing and continuing, the rectangle, ellipse and rounded rectangle builders,
angle and tangent arcs, transformed additions and appending, rectangle
recognition, bounds, containment, mutable copies and equality. They also compare
coordinate bits from the two angle-arc entry points for an equivalent sweep
(U26). Each observation has a counterpart in the public set.
