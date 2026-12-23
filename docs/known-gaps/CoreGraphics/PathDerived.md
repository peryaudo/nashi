<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/PathDerived

- 2026-12-19 (spec) The C functions that derive a path (`CGPathCreateCopyByStrokingPath`, `CGPathCreateCopyByDashingPath`, `CGPathCreateCopyByUnioningPath`, `CGPathIntersectsPath` and the others cited in `docs/spec/CoreGraphics/PathDerived.md`, "Sources") have no `api-docs` entry: their pages show an Objective-C declaration only, and the thirteen members of `CGPath` cover what they do.

- 2026-12-22 (set operations) `make conform FILTER=CoreGraphics/PathDerived` judges the area on the
  target: public 328/360 PASS.
- 2026-12-23 (close then segment) public 329/360 PASS. The 31 that do not pass are named below.

## Segment after a close

What a set operation or `normalized` does with a line, quadratic or cubic that follows a close
without a move between them is open; no rule is searched for. The target goes on from the closed
subpath's start through its last point to the segment, which agrees with what the simulator
recorded for the seeds 1006, 1013 and 1015 and not for the three below. The path fuzzer gives no
such operand to a set operation, `intersects`, `componentsSeparated` or `normalized`
(`fuzz/CoreGraphics/README.md`, "Refusals and exclusions").

The three cases are `s1003`, `s1009` and `s1012` of commit c7a50c93a0 and are not in the tree. The
operands are those of the fuzzer's seed, cut to the operations named; the recorded answers are as
`docs/spec/CoreGraphics/PathDerived.md`, "Observed by the fuzzer", gives them. A transform is
written `[a b c d tx ty]`.

- `s1003`: `addRect((-4, 69, -80, 20))` under `[2 0 0 0.5 0 0]`, `addLine(to: (79, 42))`,
  `normalized(using: .evenOdd)`. Oracle: the box of the rectangle alone. Target: box
  (-168, 34.5, 247, 10), which reaches the line's end.
- `s1009`: `addRect((3, -84, 90, -80))`, `addQuadCurve(to: (-33, 71), control: (-79, -42))`,
  `intersection(_:using: .evenOdd)` with `addRect((-76, -16, -35, -10))` under
  `[0.866 0.5 -0.5 0.866 3 4]`. Oracle: a box from x = 3, the last point before the close, to where
  the line from there to the control point meets the other rectangle. Target: an empty path.
- `s1012`: `addRect((-99, -7, 45, 45))`, `addCurve(to: (-81, -16), control1: (1, -64), control2:
  (12, -42))` under `[0 1 -1 0 5 9]`, winding rule. Oracle: the box reaches x = 69, the cubic's
  first control point. Target: box (-99, -72, 137.852012, 110), which ends at the curve.

## Set operations

The set operations, the line operations, `intersects` and `componentsSeparated` work by Clipper2 on
curves cut into chords (`docs/spec/CoreGraphics/PathDerived.md`, "Implemented rules"). Every probe of theirs that differs is listed
here with what the oracle records and what the target gives. Paths are written as move, line, curve
and close.

Start vertex, order, contact and points. The rules are in the memo, "Order of an answer". Regions and
boxes agree. What no rule covers:

- Operands with collinear overlapping sides. `set_union_side`, `set_symmetricDifference_side`,
  `components_side`, `set_union_sliver_milli`, `set_union_sliver_tenth`, `set_union_partial_side`,
  `set_symmetricDifference_partial_side`, `order_shared_full_side`, `order_shared_partial_side`,
  `order_shared_sliver_sides`: the start vertex differs (`set_union_side` records `M(0 0)`, the target
  `M(200 100)`).
- `set_union_sliver_nano`, `set_union_sliver_micro`, `order_shared_sliver_sides`: the oracle repeats a
  point, the target does not.
- A point inside a straight side. `set_intersection_nested_winding`,
  `set_intersection_nested_reverse_winding`, `set_subtracting_nested_winding`,
  `set_symmetricDifference_nested_winding`, `set_symmetricDifference_nested_reverse_winding`,
  `order_straight_side_points`: the oracle keeps (75, 40) or (25, 40), the target gives one line.
- Two lowest runs. `order_straight_side_points` (`lowY`): the oracle starts after the rightmost run,
  the target after the leftmost.
- `order_touching_other_shapes` (`holeTwoCorners`): one contour on the oracle, another walk on the
  target.
- `normalize_curve_crossing_cubic`: elements' counts agree, box height 74.981963 recorded, 75 on the
  target. Apple's curves differ where the cubic crosses itself.
- `components_crossing`: the elements agree; `contains` of (50, 50), the apex of the left triangle,
  is false on the oracle and true on the target. It belongs to `CGPath.contains(_:using:)`.

Values.

- `set_subtracting_sliver_nano`: the oracle's sliver is 9.4991229e-8 wide (`widthBits`
  `3e797fbf60000000`), the target's 1e-9 (`3e112e0be826d695`), the displacement of the operands.
- `normalize_equal_winding`: oracle `isRect` false for the union of two equal rectangles, target true.
- `clip_lineSubtracting_repeat`: oracle `M(-50 50) L(0 50) M(100 50) L(100 50) M(0 50) L(-50 50)`,
  target has `M(100 50) L(150 50) L(100 50)` for the middle piece.
- `clip_lineSubtracting_corner`: oracle `equalsFirst` true for a line that only touches the mask's
  corner, target false, as for every other line the mask leaves whole.
- `clip_lineSubtracting_reverse`: oracle contains (25, 50) and (75, 50), which lie on neither piece;
  target does not.

Nearly touching curves. Operands whose curves nearly run along one another, such as a circle and the
same circle turned by 1e-9, give a region right within the error of the chords, but as many
short elements. Slivers between curves thinner than that tolerance may be lost or kept. No probe
records such inputs.

## Values that differ

Each line gives what the oracle records and what the target gives.

- `outline_curve_cusp`: box height 82.401882, target 82.071068. How an offset curve is subdivided
  is not determined: the goldens of U10 give counts and boxes of four curves only. The target
  offsets one cubic per cubic (two per quadratic) and halves where that strays by more than a
  sixteenth of the width.
- `pattern_circle`: first box value -99.038681, target -99.005666. `pattern_cubic`: control box
  height 75.049736, target 75.0. Apple's measure of arc length is not determined (U27); the target
  measures the true length.
- `transform_circle_rotation`, `transform_rectangle_rotation`: rotated coordinates differ in their
  last bits (for example `404d7e80b5843455` recorded, `404d7e80b5843453` on the target). The target
  uses the point transform of `mutableCopy(using:)`; no single order of fused and separate
  operations tried gives all recorded bits.

## Open, not verified against the oracle

The probe set of the set operations item is closed (PROMPT.md §7.6, Bound of the review). Each point
below needs a new probe or a new oracle request.

- Start vertex, contour order and contact of contours that hold curves: the `order_*` probes ask
  polygons only.
- `CGPath.contains(_:using:)` on `lineSubtracting` and `lineIntersection` results with several open
  subpaths: no probe records points on and off each piece for horizontal, vertical and slanted
  pieces in both directions under both rules.
- `lineSubtracting` compared with its receiver by `==`: `equalsFirst` is false for a line wholly
  outside the mask (`clip_lineSubtracting_outside`) and true for a slanted line that touches the
  mask's corner (`clip_lineSubtracting_corner`). No probe records it for unchanged lines of several
  positions and directions, so what decides it is not determined.
- Set operations on nearly touching or nearly coincident curves: no probe records box, counts and
  containment of a circle united and intersected with itself turned by 1e-9 and 1e-3, or with a
  circle at tangent distance plus or minus 1e-9 and 1e-3. What "Nearly touching curves" above says
  of the target is not compared with the oracle.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/PathSets.swift`:552: lineIntersection(_:using:) and lineSubtracting(_:using:) on a receiver whose straight segments overlap one another (a line that goes back over itself, or the same segment in two subpaths) inside the mask: the target keeps one pass in lineIntersection and puts the other in lineSubtracting.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/PathSets.swift`:585: lineIntersection(_:using:) and lineSubtracting(_:using:) on a straight line that goes back over itself, where the mask holds the turning point but not the start: the target can give the whole return segment as inside the mask, including its part outside.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/PathSets.swift`:99: The CGPath set, line and intersects operations where one operand is many orders of magnitude larger than the other (a shape of size 100 with CGPath(rect: .infinite) or a rectangle of side 1e20): the target can lose the small shape and give an empty result.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/PathSets.swift`:389: Whether CGPath set operations (symmetricDifference, union, normalized) give one subpath or two where contours touch at a point at which a horizontal side crosses a slanted one, for example a self-crossing quadrilateral with one horizontal and one slanted side through the crossing.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/PathSets.swift`:135: `CGPath.lineSubtracting(_:using:)` and `lineIntersection(_:using:)` on a receiver with a line, quadratic or cubic after a close without a move: the target also treats the line from the closed subpath's start to its last point as a segment of the receiver, so it can appear in the result.
- Review finding open, not verified against the oracle: `docs/spec/CoreGraphics/PathDerived.md`:743: Area set operations on curves: the number of chords for inputs that separate a threshold of a quarter path unit from one relative to the operands' size (two circles of radius 1, 1000 and 10000 intersected, element bits), for a quadratic cut as itself or as a cubic, and the largest count for one curve.
