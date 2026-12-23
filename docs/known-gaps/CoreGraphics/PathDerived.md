<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/PathDerived

- 2026-12-19 (spec) The C functions that derive a path (`CGPathCreateCopyByStrokingPath`, `CGPathCreateCopyByDashingPath`, `CGPathCreateCopyByUnioningPath`, `CGPathIntersectsPath` and the others cited in `docs/spec/CoreGraphics/PathDerived.md`, "Sources") have no `api-docs` entry: their pages show an Objective-C declaration only, and the thirteen members of `CGPath` cover what they do.

- 2026-12-22 (set operations) `make conform FILTER=CoreGraphics/PathDerived` judges the area on the
  target: public 304/344 PASS. The 40 that do not pass are named below.

## Set operations

The set operations, the line operations, `intersects` and `componentsSeparated` work by Clipper2 on
curves flattened to a millionth of the operands' size. Every probe of theirs that differs is listed
here with what the oracle records and what the target gives. Paths are written as move, line, curve
and close.

Start vertex and order. The region and the elements agree; where a contour starts, or which contour
comes first, does not. Apple's rule is not determined: convex polygons start at their rightmost,
then highest vertex on the target, which the goldens of rectangles that meet nothing show, but
merged rectangles start elsewhere in them.

- `set_union_side`, `set_symmetricDifference_side`, `components_side`: oracle starts `M(0 0) L(200 0)`,
  target `M(200 100) L(0 100)`.
- `set_union_sliver_milli`, `set_union_sliver_tenth`: oracle starts `M(0 0)`, target at the upper
  right corner.
- `set_union_partial_side`, `set_symmetricDifference_partial_side`: oracle starts `M(0 100) L(0 0)`,
  target `M(100 25) L(200 25)`.
- `set_symmetricDifference_clockwise`: first contour, oracle from (150, 150), target from (150, 50).
- `normalize_crossing`, `normalize_stability_crossing`, `components_crossing`: oracle gives the right
  triangle first, target the left one.

Points and contours. Regions agree.

- `set_union_sliver_nano`, `set_union_sliver_micro`: the oracle keeps a fifth point on the left side
  (`L(0 100) L(0 100)`, `L(1e-06 100) L(0 100)`), target four.
- `set_intersection_nested_winding`, `set_intersection_nested_reverse_winding`,
  `set_subtracting_nested_winding`: the oracle keeps the point (75, 40) inside a straight side,
  target one line.
- `set_symmetricDifference_nested_winding`, `..._nested_evenOdd`, `..._nested_reverse_winding`,
  `..._nested_reverse_evenOdd`, `set_symmetricDifference_half_plane`, `normalize_star_evenOdd`,
  `normalize_curve_crossing_cubic`: the oracle runs contours that touch at a vertex as one (one or
  two subpaths), target as separate ones (two to five). For the crossing cubic the oracle records one
  subpath of 1 line and 3 cubics with box height 74.981963, target two subpaths of 3 cubics and
  height 75.
- `set_intersection_half_plane`, `normalize_curve_quadratic`: the oracle has a line element the
  target leaves to the close (counts 1 line, target 0).

Values.

- `set_intersection_circles`: oracle box (0, -86.512562, 100, 173.025124), target
  (0, -86.62178, 100, 173.243561), where the two circles of cubics cross. Apple's curves here are
  coarser.
- `set_subtracting_sliver_nano`: the oracle's sliver is 9.4991229e-8 wide (`widthBits`
  `3e797fbf60000000`), the target's 1e-9 (`3e112e0be826d695`), the displacement of the operands.
- `normalize_equal_winding`: oracle `isRect` false for the union of two equal rectangles, target true.
- `clip_lineSubtracting_repeat`: oracle `M(-50 50) L(0 50) M(100 50) L(100 50) M(0 50) L(-50 50)`,
  target has `M(100 50) L(150 50) L(100 50)` for the middle piece.
- `clip_lineSubtracting_corner`: oracle `equalsFirst` true for a line that only touches the mask's
  corner, target false, as for every other line the mask leaves whole.
- `clip_lineSubtracting_reverse`: oracle contains (25, 50) and (75, 50), which lie on neither piece;
  target does not.
- `clip_lineIntersection_self_crossing`: oracle contains (25, 50), target does not.
- `clip_lineSubtracting_self_crossing`: oracle contains (25, 50), target does not. Which open
  subpaths Apple closes is not settled, as under `pattern_closed`.

Nearly touching curves. Operands whose curves nearly run along one another, such as a circle and the
same circle turned by 1e-9, give a region right within the flattening tolerance, but as thousands of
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
- `pattern_closed`, `pattern_corner`: (15, 2), (35, 2) and (55, 2) are recorded inside the dashed
  path, target outside. The recorded elements agree; the difference is in `CGPath.contains(_:using:)`
  on several open subpaths, which the target closes each. Which subpaths Apple closes is not settled
  by these two goldens.
- `transform_circle_rotation`, `transform_rectangle_rotation`: rotated coordinates differ in their
  last bits (for example `404d7e80b5843455` recorded, `404d7e80b5843453` on the target). The target
  uses the point transform of `mutableCopy(using:)`; no single order of fused and separate
  operations tried gives all recorded bits.

## Open, not verified against the oracle

The probe set of the set operations item is closed (PROMPT.md §7.6, Bound of the review). Each point
below needs a new probe or a new oracle request.

- Start vertex and contour order of merged or crossing polygons: no probe records whole element lists
  for two rectangles merged along a side in both operand orders and at several places, merged
  triangles and concave polygons, or two crossing contours mirrored and swapped. The goldens in
  "Start vertex and order" above show differences but do not determine a rule.
- When `symmetricDifference` and `normalized` give contours that touch at a vertex as one subpath:
  no probe records element lists of two squares touching at one and at two corners produced by each
  operation. The self-crossing cubic and the star under even-odd are each observed by one public
  golden (`normalize_curve_crossing_cubic`, `normalize_star_evenOdd`), which do not determine the
  rule.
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
