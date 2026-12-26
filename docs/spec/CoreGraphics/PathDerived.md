<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/PathDerived

Spec memo for the paths `CGPath` derives from a path: the transformed, stroked and dashed copies,
and the operations added in iOS 16 (PROMPT.md §7.6). The target implements all thirteen (see "Implemented rules"; differences in the known gaps).
"Documented behavior" is an own-words summary of the cited pages. "Candidate rules" is Nashi's own
derivation, evaluated against the public oracle recordings below.

## Sources

Read 2026-12-19, one page at a time, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`.
`D` stands for `https://developer.apple.com/documentation/coregraphics`, `P` for `D/cgpath`, `S` for
`https://developer.apple.com/documentation/swiftui/path`.

| Tag | Page |
|---|---|
| [P] | P |
| [using] | P/copy(using:) |
| [stroke], [cStroke] | P/copy(strokingwithwidth:linecap:linejoin:miterlimit:transform:), D/cgpathcreatecopybystrokingpath |
| [dash], [cDash] | P/copy(dashingwithphase:lengths:transform:), D/cgpathcreatecopybydashingpath |
| [norm], [cNorm] | P/normalized(using:), D/cgpathcreatecopybynormalizing |
| [union], [cUnion] | P/union(_:using:), D/cgpathcreatecopybyunioningpath |
| [inter], [cInter] | P/intersection(_:using:), D/cgpathcreatecopybyintersectingpath |
| [sub], [cSub] | P/subtracting(_:using:), D/cgpathcreatecopybysubtractingpath |
| [sym], [cSym] | P/symmetricdifference(_:using:), D/cgpathcreatecopybysymmetricdifferenceofpath |
| [lineI], [cLineI] | P/lineintersection(_:using:), D/cgpathcreatecopyoflinebyintersectingpath |
| [lineS], [cLineS] | P/linesubtracting(_:using:), D/cgpathcreatecopyoflinebysubtractingpath |
| [comp], [cComp] | P/componentsseparated(using:), D/cgpathcreateseparatecomponents |
| [flat], [cFlat] | P/flattened(threshold:), D/cgpathcreatecopybyflattening |
| [meets], [cMeets] | P/intersects(_:using:), D/cgpathintersectspath |
| [S] | S |
| [sNorm], [sUnion], [sInter], [sSub], [sSym] | S/normalized(eofill:), S/union(_:eofill:), S/intersection(_:eofill:), S/subtracting(_:eofill:), S/symmetricdifference(_:eofill:) |
| [sLineI], [sLineS] | S/lineintersection(_:eofill:), S/linesubtraction(_:eofill:) |

The ten `CGPath` pages from [norm] to [meets], and the C pages beside them, hold a declaration and
platform versions and no other text. The SwiftUI pages describe operations of the same names on
`Path`. That the two families behave alike is not documented: what comes from an [s…] page is an
expectation here, never a fact about `CGPath`.

Facts cited as `CGPath` or `Stroke` are oracle answers of [CGPath.md](CGPath.md) and
[Stroke.md](Stroke.md), recorded there with their goldens.

## Scope

Thirteen methods of `CGPath`: `copy(using:)`,
`copy(strokingWithWidth:lineCap:lineJoin:miterLimit:transform:)`,
`copy(dashingWithPhase:lengths:transform:)`, `normalized(using:)`, `union(_:using:)`,
`intersection(_:using:)`, `subtracting(_:using:)`, `symmetricDifference(_:using:)`,
`lineIntersection(_:using:)`, `lineSubtracting(_:using:)`, `componentsSeparated(using:)`,
`flattened(threshold:)` and `intersects(_:using:)`.

- Their entries in `api-docs/CoreGraphics.json` carry `"area": "CoreGraphics/CGPath"`, the area that
  owns the type (ADR-0186, Decision (2)), and name compile probes of this area,
  `CoreGraphics/PathDerived/compile_CGPath_<name>_<labels>`.
- `CGPath` is transcribed whole since [CGPathInventory.md](CGPathInventory.md) added `typeID`.
- Availability is what each page states. The pages of the ten operations give no version for
  visionOS, and that of `copy(using:)` none for tvOS, so the entries leave these out.
- Building, elements, boxes, containment and equality of paths belong to `CoreGraphics/CGPath`;
  strokes and dashes painted in a context to `CoreGraphics/Stroke`;
  `CGContext.replacePathWithStrokedPath()` to `CoreGraphics/CGContext`.
- The C functions have no entry (`docs/known-gaps/CoreGraphics/PathDerived.md`).

## Documented behavior

Copies
- D1. `copy(using:)` gives a new immutable path, each element transformed; nil means no transform.
  The result is optional. [using]
- D2. `copy(strokingWithWidth:...)` gives a path which, when filled, paints the pixels that stroking
  the original with the same width, cap, join and miter limit would. The width must be above 0. Only
  the transform has a default, the identity. [stroke]
- D3. With a miter join, a corner whose miter length divided by the line width is above the limit
  becomes a bevel. [stroke] [cStroke]
- D4. `copy(dashingWithPhase:lengths:transform:)` takes painted and unpainted lengths in turn; the
  phase is how far into the pattern the line starts; an empty array means no dashes. The pages say that
  filling the result paints what stroking the original with the dashes would, though the call takes no
  line width. [dash] [cDash]
- D5. The order of the transform is told in two ways: the Swift pages apply it to the path before the
  work [stroke] [dash], the C pages to the elements of the converted path [cStroke] [cDash]. U11 and U25 show conversion followed by transformation, consistent with the C pages and
  contrary to the Swift pages.

Operations from iOS 16
- D6. Each takes a fill rule, nonzero winding by default, except `flattened`, whose only argument is a
  `CGFloat` threshold. `intersects` gives a `Bool`, `componentsSeparated` an array, the others a path;
  none is optional. [norm] to [meets]
- D7. The C functions call the other operand the mask path, except that of `intersects`, which numbers
  the two. [cInter] [cMeets]

What SwiftUI documents for `Path`, as an expectation
- E1. `normalized`: no self-intersection, a normalized orientation, weakly simple; both fill rules
  fill the result alike. Its default rule is even-odd, unlike that of `CGPath`. [sNorm]
- E2. `union`, `intersection`, `subtracting`, `symmetricDifference`: the set operation on the filled
  regions of the two paths. Open subpaths count as closed. Both fill rules fill the result alike.
  [sUnion] [sInter] [sSub] [sSym]
- E3. `lineIntersection` keeps the parts of the receiver's line that lie over the filled region of the
  other path, `lineSubtraction` (in `CGPath`, `lineSubtracting`) the parts that do not. A subpath that
  is cut becomes open; a closed subpath that does not meet the other path stays closed. [sLineI] [sLineS]
- `componentsSeparated`, `flattened` and `intersects` have no counterpart among the members that [S]
  lists, so nothing is documented of them beyond their declarations: not what a
  component is, not what the threshold measures, not whether touching counts.

## Candidate rules

The following proposed rules are evaluated against the recordings in the answers below.

- Stroke: the outline is at half the width on both sides, with the caps, joins and miter limit that
  `Stroke` U11–U18 recorded for painted strokes.
- Miter ratio of a corner with inner angle `a`: `1 / sin(a / 2)`; 1.4142 at a right angle.
- Dashes: positions along the path are lengths; with a pattern of total length `T`, a phase `p` starts
  at `p` modulo `T`. A list of odd count is used twice over to make a period (`Stroke` U23, U24).
- The result of dashing is the center line cut into open subpaths, since no width is given.
- Set operations: E2. A point `q` lies in the result exactly when the Boolean operation on "`q` lies
  in the one" and "`q` lies in the other" says so, each under the rule given. This predicts
  containment away from edges and says nothing of elements.
- Flattening: the distance between the curve and its chords is at most the threshold. `n` equal chords
  of a circle of radius `r` are at most `r * (1 - cos(pi / n))` away from it.

## How to record

- **Shape of a record.** For every derived path: `isEmpty`; `boundingBoxOfPath` (with `isNull`; the
  other box where a unit asks); the number of elements of each of the five types, and of subpaths;
  containment, under both rules, of the points the unit states. Below, "counts" means these numbers.
- Add the **whole element list**, types and points in order, when the operands are made of lines
  only, or when the unit asks. For results with many curves the counts, the boxes and the points stand
  for the elements.
- Containment points keep away from every edge of every candidate answer; curved outlines are sampled
  at least 1 point off unless the unit brackets an edge. The edge of a fill is settled in
  `CoreGraphics/CGPath` and not asked again.
- Never read `points` of a `closeSubpath` element, nor any element after the callback returned.
- Inputs marked (own probe) may end the process, so nothing else belongs in that probe. If one does end
  it, the memo records only that, the precondition and the probes that bound it.
- Every input is small: no dash pattern gives more than about 100 dashes, and no threshold below
  1e-3 is used except 0 and negative values, each in its own probe.
- Abbreviations: `R(x, y, w, h)` is `CGPath(rect:transform:)` without a transform; `A` is
  `R(0, 0, 100, 100)`; `B` is `R(50, 50, 100, 100)`; `C` is the circle of radius 100 about the origin,
  made with `CGPath(ellipseIn:transform:)`; "line p–q" is a move and a line. "Winding" and "even-odd"
  are the two rules, winding where none is named.

## Oracle questions and inputs

Transformed copy
- U1. `copy(using:)` of `A`, of `C` and of an empty path, with nil, a pointer to the identity, a
  rotation by `.pi/6` and scale (0, 1): non-nil, or nil for some of them? Element lists. Is the
  result equal to `mutableCopy(using:)` with the same pointer (bits for the rotation)? Equal to the
  original for nil and the identity?
- U2. `copy(using:)` of a mutable path: changing the original afterwards leaves the copy as it was.
  Of a path with an infinite rectangle, and with a transform holding NaN (own probe each).

Stroked copy: outline
- U3. Line (0, 0)–(100, 0), width 10, each cap. Box `(0, -5, 100, 10)` for butt, `(-5, -5, 110, 10)` for
  square and round. Element lists: start point, direction, number of lines and curves, closed or not.
- U4. Corner (0, 0), (100, 0), (100, 100), width 20, butt, limit 10, each join. Points (108, -8),
  (106, -6), (104, -4): all three for miter, the last two for round, the last for bevel. Element lists.
- U5. The inner side of the joint of U4: does the outline cross itself there, or meet in one point
  (90, 10)? The element list tells; so does a point covered twice, (95, 5), when the rules disagree.
- U6. Miter limit on the corner of U4: 1.4, 1.42, then 0 and -1 (own probe each). Arms (±28, -21) from
  an apex at the origin, width 24, whose ratio is exactly 1.25: limits 1.2, 1.25, 1.3, with a point
  12 above the apex, as in `Stroke` U13.
- U7. Closed outline: `A`, width 20, miter. Box `(-10, -10, 120, 120)`; (50, 50) outside, (0, 50) inside.
  One closed subpath on each side, in opposite directions (so both rules agree), or another structure?
  From which corner does each start? The same for a hand-drawn closed square and one that returns to
  its start by a line without a close (two caps, no join: (-8, -8) outside).
- U8. `R(0, 0, 8, 8)` with width 24, and a circle of radius 4 with width 24: is the center inside?
  (`Stroke` U22 painted it for the rectangle and not for the ellipse.)
- U9. Overlap: a line that crosses itself, (0, 0), (100, 100), (100, 0), (0, 100), width 10; and two
  crossing lines as two subpaths. Are the crossings merged, or covered twice (the rules disagree at
  (50, 50))? Counts.
- U10. Curves, width 20, butt: `C`; the quadratic (0, 0), (50, 100), (100, 0); the cubic (0, 0),
  (0, 100), (100, 100), (100, 0); the cubic with a cusp (0, 0), (100, 100), (0, 100), (100, 0). Counts by type
  (are the offsets quadratics, cubics or lines?), boxes, and for `C` the points at 0 and 45 degrees
  at radii 89, 89.9, 90.1, 109.9, 110.1, 111.

Stroked copy: transform, state and unusual input
- U11. Transform scale (4, 1), width 8, butt. Line (0, 0)–(10, 0): box height 8 under either order;
  line (0, 0)–(0, 10): box `(-4, 0, 8, 10)` if the path is transformed first, `(-16, 0, 32, 10)` if the
  outline is. A translation and a singular scale (0, 1) as well.
- U12. Degenerate: an empty path; a move only; a line to the same point; a move and a close; each cap,
  width 24. Empty result, or a disc or square (`Stroke` U18 painted a square turned by 45 degrees).
  The points ±14 along the axes and (±7, ±7), (±10, ±10) separate these.
- U13. A reversal (0, 0), (50, 0), (0, 0), width 24, each join: how far past (50, 0) the outline goes.
- U14. Width 0, width -10, width infinite, width NaN (own probe each): empty, the path itself, the
  outline for the absolute value, or the process ends. Width 1e-3 as a control.
- U15. A path with several subpaths (two lines, one rectangle, a final lone move): order of the
  outlines, and what the lone move leaves.
- U16. Does filling agree with the painted stroke? Points of U4, U7 and U8 repeat the geometry of
  `Stroke` U12, U17 and U22, so the answers can be compared without drawing.

Dashed copy
- U17. Line (0, 0)–(100, 0), lengths [30, 10], phase 0. Open center-line pieces (0–30, 40–70, 80–100, six
  elements, box of height 0), or outlines of some width. Element list.
- U18. Phase on that line: 5, 35, 30 (starts exactly on a gap), 40, 75, -5. Candidate for 35, 75 and
  -5: pieces 5–35, 45–75, 85–100. Phase -5 taken as 5 would begin with 0–25, taken as 0 with 0–30.
- U19. Ends that fall on a boundary: lengths [30, 10] on lines of length 70 (a dash ends there) and 80 (a
  gap ends there): is an empty piece added at the end? With phase 30 on 70, at the start?
- U20. Odd counts on the line of U17: [30] (pieces 0–30, 60–90) and [10, 20, 30] (0–10, 30–60, 70–90).
- U21. Empty `lengths`: the path unchanged and equal, an empty path, or the process ends (own probe).
- U22. Zeros: [0, 20] (pieces of length zero, kept as a move and a line, or dropped), [20, 0] (one line, or
  five abutting pieces), [0, 0] (own probe, through `harness/limited` on Linux).
- U23. [20, -10], [-20, 10], [NaN, 10], [.infinity, 10], [20, .infinity]; phase NaN and infinite (own
  probe each). The infinite phase on the U17 line with lengths [30, 10] timed out after 10 seconds
  on the oracle (request 001797674198473-198aa5d9); that probe was discarded. No result is known
  for that input. The finite phases of U18 remain as controls.
- U24. Corners and closing. (0, 0), (100, 0), (100, 100) with [30, 10]: the piece 80–110 has both lines
  with the corner between. `A` with [60, 30]: the last piece, 360–400, ends where the first begins; five
  subpaths, or four with the two joined through the corner (0, 0)? Is a close element ever present?
  `A` with [1000, 10], longer than its outline: is it closed?
- U25. Transform scale (4, 1), line (0, 0)–(20, 0), lengths [4, 4]. Path first: ten pieces of length 4.
  Result scaled: three pieces, 0–16, 32–48, 64–80.
- U26. Each subpath starts the pattern afresh: two lines of length 50 with [30, 10]. A subpath that is
  a lone move, a line of length zero, and an empty path: what is left.
- U27. Curves: `C` with [100, 100]. Are pieces cubics or lines? Counts, and the end point of
  the first piece, near (54.030, 84.147). The cubic of U10 with [40, 20]: end points, which tell how
  arc length is measured.
- U28. A dashed copy then stroked, width 10, each cap, on the line of U17 and the corner of U24:
  caps at each piece, join inside the piece. Boxes and counts.

Normalizing
- U29. `A.normalized()`: element list, start corner, direction, equality with `A` and `isRect`. The same
  for the clockwise square by hand, which shows the normalized direction, for an open square (is a
  close added?) and for a square with an extra point in the middle of a side (is it dropped?).
- U30. Two triangles crossing: (0, 0), (100, 100), (100, 0), (0, 100), close. Their windings are
  opposite. Is (50, 50) a vertex, in two subpaths or in one that passes it twice? Directions by signed
  area. Points (10, 50) and (90, 50) inside under both rules.
- U31. The five-pointed star drawn in one stroke, radius 100 about the origin: under winding the center
  is inside and the outline has ten vertices; under even-odd the center is a hole. Directions of hole
  and outside.
- U32. `R(0, 0, 100, 100)` with `R(25, 25, 50, 50)` in the same path, same and opposite directions, both
  rules: one subpath or two, and the direction of the hole. Two overlapping and two equal rectangles
  in one path.
- U33. Degenerate: empty path, lone move, a single line, a path of zero area (there and back),
  `R(0, 0, 0, 100)`: empty result or elements kept.
- U34. Curves: `C.normalized()` and the quadratic of U10. Element types kept, or lines, or cubics for a
  quadratic? Counts, box, and whether the result equals the input. A cubic that crosses itself:
  (0, 0), (150, 100), (-50, 100), (100, 0).
- U35. Is it stable: does normalizing the results of U30 and U31 again give equal paths?

Set operations
- U36. `A` and `B` through the four operations, with element lists. Candidate boxes: union
  (0, 0, 150, 150), intersection (50, 50, 50, 50), `A` minus `B` (0, 0, 100, 100), difference
  (0, 0, 150, 150). Points (25, 25), (75, 75), (125, 125), (125, 25). Is the symmetric difference one
  subpath through (100, 50) and (50, 100) twice, or two? `B` minus `A`, and the other order of the
  commutative three: equal paths, or other start points?
- U37. Disjoint: `A` and `R(200, 0, 50, 50)`. Union of two subpaths in which order; intersection empty with
  null box; subtraction equal to `A`?
- U38. Contained: `A` and `R(25, 25, 50, 50)`, both ways. The hole of `A` minus the inner one, its
  direction, and both rules at (50, 50). The inner one minus `A`: empty.
- U39. Equal operands: the same object, and a path built again. Union equal to `A`; subtraction and
  difference empty.
- U40. Touching: `A` and `R(100, 0, 100, 100)` (a whole side), `R(100, 25, 100, 50)` (part of a side),
  `R(100, 100, 50, 50)` (a corner). Union: is the shared side gone, and are the points on it dropped?
  Intersection: empty, or a degenerate line or point?
- U41. An empty operand on either side; a lone move; a single line across `A`. Does a line without area
  leave anything in a union?
- U42. Open subpaths: the open square by hand with `B`, compared with the closed one.
- U43. The rule. Receiver with two nested rectangles in the same direction (U32), other
  `R(40, 40, 200, 20)`; then the roles exchanged: under winding and even-odd, all four operations. Points
  (50, 50), (50, 30), (90, 50), (10, 10) and (150, 50) show that the rule holds for both operands, or
  for one. Do both rules fill the results alike?
- U44. Opposite directions of the operands: `A` with the clockwise form of `B`. Same results as U36?
- U45. Curves: `C` with `R(0, -200, 200, 400)`, and `C` with the circle of the same radius about (100, 0),
  all four operations. Element types and counts, boxes, points (50, 0), (-50, 0), (150, 0). The circles
  cross at (50, ±86.60254037844386): the intersection's box shows it to the recorded precision.
- U46. Closeness: `A` with `R(d, 0, 100, 100)` for `d` = 1e-9, 1e-6, 1e-3 and 0.1: is the sliver of the
  subtraction kept (box, `isEmpty`), and what are the union's counts? This brackets a tolerance.
  The geometry of U36 times 1e-3 and times 1e6 shows whether it follows the size of the operands.
- U47. Operands with a NaN control point, an infinite rectangle and a null rectangle (own probe each).

Operations on lines
- U48. Line (-50, 50)–(150, 50) with `A`: the intersection 0–100, the subtraction two pieces, in path
  order and direction. Element lists. The line drawn the other way round. With a line wholly inside, and
  one wholly outside.
- U49. `A` as the line and `B` as the other, both operations. Intersection: (100, 50), (100, 100),
  (50, 100), open. Subtraction: one piece through the start (0, 0), or two pieces split there.
- U50. A closed subpath wholly inside and one wholly outside the other path: does the close element
  stay, and does the kept path equal the original?
- U51. Lines along a side: (0, 0)–(100, 0) and (-50, 0)–(150, 0) with `A`. Is the side inside for the
  intersection, for the subtraction, for both or for neither? A line that touches only the corner:
  (-50, 50)–(50, -50).
- U52. The rule: line (-50, 50)–(150, 50) with the nested rectangles of U32 under both rules. A receiver
  that crosses or repeats itself: is it normalized, or kept piece by piece? For the self-crossing
  receiver, use (-50, -50), (150, 150), (150, -50), (-50, 150), with `A` for line intersection
  and `R(0, 0, 30, 100)` for line subtraction. Both results can retain the crossing at (50, 50);
  the complete element lists show whether it is split or preserved.
- U53. Curves as the line: `C` with `R(0, -200, 200, 400)`; a quadratic cut once. Types, counts and
  end points. A curved other: line (-200, 0)–(200, 0) with `C`.
- U54. An empty receiver, an empty other, a lone move as the receiver, an other without area (a line).

Components
- U55. `A` and `R(200, 0, 50, 50)` in one path: two, in which order. `A` alone: one, equal to `A`? Empty
  path, lone move, single line: no component, or one.
- U56. Nested rectangles, same and opposite direction, both rules: one component with a hole, two, or
  one solid. A rectangle in the hole of another (three nested, even-odd): two components, and which
  comes first.
- U57. Overlapping rectangles, rectangles sharing a side, and sharing one corner: merged into one, or
  separate? The path of U30, and `C` with a disjoint circle: are the elements those of the input, or
  normalized? Counts and boxes of each component.

Flattening
- U58. `C` with thresholds 10, 1, 0.1, 0.01: number of lines, box, and the largest distance of a
  chord's middle from the circle. Record that distance as a number, so that the rule "at most the threshold" can be
  checked, and the whole element list for 10. Are the joints of the four cubics kept as vertices?
- U59. The quadratic and the cubic of U10 with 1 and 0.1; a straight cubic, and a small circle of radius 1
  with threshold 10: one line for each curve, or fewer?
- U60. Lines, moves and closes stay: `A` (equal, `isRect`), an open path, a final lone move, an empty
  path. Threshold 0, -1, NaN and infinity with `C` (own probe each).

Meeting
- U61. `intersects` for `A` with `B`, a disjoint, a contained, an equal, a side-sharing and a
  corner-sharing rectangle, and both orders of each. `C` with `R(80, 80, 10, 10)`, whose boxes overlap
  while the shapes do not. Crossing lines without area; a line across `A`; a line inside `A`; empty
  paths; a lone move inside `A`. A rectangle in the hole of two nested rectangles under both rules, as
  receiver and as other. `A` with `R(100 - d, 0, 50, 50)` and `R(100 + d, 0, 50, 50)` for `d` = 1e-9, 1e-6
  and 1e-3.

All derived paths
- U62. The results do not follow later changes of a mutable receiver or other operand, and the operands
  are left unchanged. One stroked copy and one union are enough.

### Order of set results

Start vertex, contour order and points on straight sides. Each probe records, for every case, the
number of subpaths and the whole element list. "High" and "low" are larger and smaller coordinates.
The answers are under "Order of an answer".

- U63. Start vertex of one convex contour under `normalized`: a quadrilateral with four different
  extreme vertices and its two mirror images, with every vertex first in both directions; triangles
  and rectangles with a horizontal or vertical side at each extreme.
  `order_start_convex_{quadrilateral,flat_sides}`.
- U64. Start vertex of one concave contour: a notched square opening each way, an L in four
  rotations, two combs with arms of unequal length, and one notch with every vertex first in both
  directions. `order_start_concave_{shapes,turns}`.
- U65. Merged and crossing polygons: the four operations in both operand orders on squares offset
  along each diagonal and on two crossing triangles and their mirror images; a bowtie, mirrored and
  with the axes exchanged, normalized and separated. `order_merged_squares_{high,low}`,
  `order_crossing_{triangles,bowtie}`.
- U66. One shared side: union and symmetric difference with a full and a partial neighbour on each
  side, and union with copies offset by 1e-6. `order_shared_{full_side,partial_side,sliver_sides}`.
- U67. Order of contours that do not meet: pairs placed level, stacked and diagonal, three squares
  in every input order, and outlines with two holes. `order_contours_{two_apart,several}`.
- U68. Contours that touch at vertices: squares at each diagonal, triangles apex to apex, a
  difference touching at two points, and holes touching their outline.
  `order_touching_{square_corners,other_shapes}`.
- U69. Points kept on straight sides: nested squares cut by a band through each side, and a square
  with one collinear point on each side. `order_straight_side_points`.

## Recorded oracle answers

All citations in this section are public golden basenames under
`conformance/goldens/CoreGraphics/PathDerived/` (suffix `.json`).
A brace list expands to the indicated basenames. Counts are ordered move, line,
quadratic, cubic, close. The goldens retain the full numerical records.

### Copies and stroke

- U1. All twelve results exist and equal the corresponding mutable copy. Nil and
  identity equal the input; rotation and singular scale differ except for empty
  paths. The singular scale retains element types and collapses x to zero.
  `transform_{rectangle,circle,empty}_{nil,identity,rotation,singular}`.
- U2. The before and after records of the translated mutable copy agree.
  Infinite rectangle yields the finite extreme rectangle with width and height
  equal to Double's greatest finite magnitude; a NaN transform returns nil.
  `transform_independence`, `transform_infinite`, `transform_nan`.
- U3. The three predicted boxes hold. All start at (0,5), travel toward positive
  x and explicitly return to the start before closing. Butt has four lines,
  square eight, round two lines and four cubics. `outline_cap_{butt,square,round}`.
- U4. All three point predictions hold under both rules. Miter, bevel and round
  have respectively nine lines, eight lines, seven lines and one cubic.
  `outline_join_{miter,bevel,round}`.
- U5. The inner join runs through (100,10) and (90,0), crossing the offset sides
  instead of trimming them at (90,10). Both rules contain the sampled (95,5).
  `outline_join_{miter,bevel,round}`.
- U6. Limit 1.4, zero and negative select the bevel; 1.42 selects the miter.
  At ratio 1.25 the equal and above cases have the apex (0,15), below has only
  the bevel at y=9.6. This supports the candidate ratio and inclusive limit.
  `outline_limit_{below,above,zero,negative}`, `outline_exact_limit_{below,equal,above}`.
- U7. Rectangle and explicit close have identical two-outline lists, inner
  starting (0,10), outer (0,-10), with opposite traversal and twenty total
  lines. The returned but unclosed square has one contour with nineteen lines;
  (-8,-8) is outside. Both rules agree at the sampled points.
  `outline_square_{rect,closed,returned}`.
- U8. Wide rectangle contains its center under winding only; wide ellipse
  excludes it under both rules. Both have box (-12,-12,32,32).
  `outline_wide_{rect,ellipse}`.
- U9. Crossings are retained, with winding true and even-odd false at the
  crossing. One crossing path has one contour and fourteen lines; two crossing
  subpaths have two contours and eight lines. `outline_{self_crossing,subpath_crossing}`.
- U10. Circle offsets have eight cubics in two closed contours and box
  (-110,-110,220,220); at both angles only radii 90.1 and 109.9 are inside.
  Quadratic, cubic and cusp offsets have two lines and respectively four, two
  and sixteen cubics in one closed contour. Cusp containment differs by rule
  at the second sampled point. `outline_curve_{circle,quadratic,cubic,cusp}`.
- U11. Vertical box (-16,0,32,10), horizontal (0,-4,40,8), singular
  (0,-4,0,8) and translation (7,7,100,8) show that the outline is transformed
  after stroking. `outline_transform_{vertical,horizontal,singular,translation}`.
- U12. Empty and move-only give empty outlines for all caps. Zero line and
  closed move give empty for butt, a four-cubic disc for round and a diamond
  of three lines and close for square, with extent ±16.970563.
  `outline_degenerate_{empty,move,zero,closed_move}_{butt,round,square}`.
- U13. Bevel and miter end at x=50 with the same repeated contour; round
  extends to x=62 with one cubic. `outline_reversal_{bevel,miter,round}`.
- U14. Contrary to D2's positive-width requirement, zero produces a collapsed
  outline, negative 10 behaves like positive 10, and NaN and infinity retain
  four line elements with NaN points and null boxes. Small positive width
  gives height .001. `outline_width_{zero,negative,nan,infinite,small}`.
- U15. Two line outlines precede the inner and outer rectangle outlines;
  the last lone move contributes nothing. `outline_subpath_order`.
- U16. The half-width, caps and joins candidate is supported by U3–U7;
  winding containment agrees with the earlier Stroke observations for the
  wide rectangle and ellipse (U8). Even-odd can differ for overlapping outlines
  (U8–U9), so filling equivalence must account for the fill rule.
  `outline_join_{miter,round,bevel}`, `outline_square_rect`,
  `outline_wide_{rect,ellipse}`, `outline_self_crossing`.

### Dash

- U17. Open center-line pieces 0–30, 40–70, 80–100, with six elements and
  zero height. This resolves the misleading filling wording in D4.
  `pattern_regular`.
- U18. Phase 5 starts at 0–25, phase 30 at 10–40, phase 40 repeats phase 0.
  Phases 35, 75 and -5 all yield 5–35, 45–75, 85–100.
  `pattern_phase_{five,boundary,period,gap,large,negative}`.
- U19. No extra piece at the start or end boundary. `pattern_{dash_end,gap_end,gap_start}`.
- U20. Both odd-count predictions hold, supporting the doubled-period rule.
  `pattern_lengths_{single,odd}`.
- U21. Empty lengths retain the single line's elements with a false equality
  record. `pattern_lengths_empty`.
- U22. Zero dash yields five tiny dashes of recorded length .000015; zero
  gap gives five abutting separate pieces; all zero gives empty.
  `pattern_lengths_{zero_dash,zero_gap,all_zero}`.
- U23. Negative lengths behave as their magnitudes. NaN dash, infinite dash
  and NaN phase retain a single whole line; infinite gap retains 0–20. Infinite
  phase timed out and has no golden (discard recorded above). An infinite phase
  is outside the observed terminating inputs; repeat runs of that same call
  cannot be relied on to finish. The finite phase controls establish behavior
  on terminating inputs without assigning a result to infinity.
  `pattern_lengths_{negative_dash,negative_gap,nan,infinite_dash,infinite_gap}`,
  `pattern_phase_nan`.
- U24. The corner dash retains both lines through the corner. The closed
  square has five separate open pieces, and a dash longer than the perimeter
  gives one open piece returning to its start. `pattern_{corner,closed,long_closed}`.
  The public probes `pattern_outline_seam_meeting` and
  `pattern_outline_seam_full` extend U24 to the resulting stroked outline.
  They record winding containment around the starting corner of a 64-unit
  square with [50,30] and [300,20], respectively, using width 16, butt
  caps and miter joins. Both record the outside starting diagonal as
  outside the outline and the two adjacent side samples and inner diagonal
  as inside. The longer dash also contains the outside diagonal at the
  next corner. These observations agree with the separate open ends
  recorded by the dash-element probes.
- U25. The recorded pieces 0–16, 32–48, 64–80 establish dashing before
  transformation, consistent with the C page. `pattern_transform`.
- U26. The pattern restarts on each line. Empty, lone move and zero-length
  line all give empty. `pattern_subpaths`, `pattern_degenerate_{empty,move,zero}`.
- U27. Circle has four pieces with five cubics, first endpoint
  (53.990088,84.1874). Cubic has four cubic pieces, first endpoint
  (6.453039,39.266974), last (99.99999,.053629). The arc length approximation
  is not determined by these samples. `pattern_{circle,cubic}`.
- U28. Line outlines have three closed contours; corner outlines five. Each
  piece receives its own caps and the corner piece retains its join. Butt
  corner box (0,-5,105,95), round and square (-5,-5,110,100).
  `pattern_outline_{line,corner}_{butt,round,square}`.

### Normalization and set operations

- U29. All four squares become a rectangle starting at (100,100), then
  (0,100), (0,0), (100,0), close, positive signed area. Extra collinear
  point disappears; all equality records with input are false.
  `normalize_{rect,clockwise,open,extra}`.
- U30. Two positive-area triangles meet at (50,50), right first, left second;
  both rules contain the sampled lobes. `normalize_crossing`.
- U31. Winding gives one ten-vertex outline containing center; even-odd gives
  two contours with repeated vertices and an excluded center. Their sampled
  containment agrees under both output rules. `normalize_star_{winding,evenOdd}`.
- U32. Nested same-direction winding removes inner rectangle; even-odd and
  opposite direction under either rule give a negative-area hole. Overlapping
  rectangles give one contour for winding, two for even-odd. Equal rectangles
  give one for winding and empty for even-odd.
  `normalize_nested_{same,opposite}_{winding,evenOdd}`,
  `normalize_{overlap,equal}_{winding,evenOdd}`.
- U33. All five degenerates produce empty. `normalize_degenerate_{empty,move,line,reversal,zero_width}`.
- U34. Circle has four cubics; quadratic becomes one cubic and one line;
  crossing cubic has three cubics and one line, all closed. None equals input.
  `normalize_curve_{circle,quadratic,crossing_cubic}`.
- U35. Both recorded second normalizations equal the first.
  `normalize_stability_{crossing,star}`.
  E1 is supported on these specimens: output containment agrees and polygon
  lobes are separated or touch at vertices, with the hole oppositely oriented.
- U36. All four boxes and sampled containment match the set predictions.
  Union, intersection, subtraction and symmetric difference have respectively
  seven, three, five and ten lines; difference has two contours. The three
  commutative operations commute exactly here. Reverse subtraction has the
  other lobe. `set_{union,intersection,subtracting,symmetricDifference}_{overlap,reverse}`.
- U37. Disjoint union lists A first then the smaller rectangle; intersection
  is empty, subtraction is normalized A with false equality.
  `set_{union,intersection,subtracting,symmetricDifference}_disjoint`.
- U38. Subtraction and symmetric difference have opposite-direction hole
  excluded under both rules; reverse subtraction empty; union outer and
  intersection inner. `set_{union,intersection,subtracting,symmetricDifference}_{contained,inside}`.
- U39. Equal and same-object operands give normalized A for union and
  intersection (false equality), empty for subtraction and symmetric difference.
  `set_{union,intersection,subtracting,symmetricDifference}_{equal,same_object}`.
- U40. Intersection is empty for all three touches. Union along a full side
  makes a four-vertex rectangle, partial side an eight-vertex outline, corner
  touch two rectangles. `set_{union,intersection,subtracting,symmetricDifference}_{side,partial_side,corner}`.
- U41. Empty, lone move and line contribute no filled region; union with A
  gives normalized A. Intersection is empty.
  `set_{union,intersection,subtracting,symmetricDifference}_{empty_left,empty_right,move,line}`.
- U42. Open square yields the same four recorded paths as closed square.
  `set_{union,intersection,subtracting,symmetricDifference}_open`.
- U43. The chosen rule affects both operands, as shown by the nested and
  role-reversed samples. Both output rules agree at every recorded point.
  `set_{union,intersection,subtracting,symmetricDifference}_nested_{winding,evenOdd,reverse_winding,reverse_evenOdd}`.
- U44. Clockwise B gives the same records of geometry as B.
  `set_{union,intersection,subtracting,symmetricDifference}_clockwise`.
  E2 and the Boolean containment rule are supported for these recorded samples.
- U45. Half-plane intersection has two cubics and one line, subtraction
  two cubics and close, union two cubics and four lines, symmetric difference
  four cubics and five lines. Two-circle result cubic counts in that same
  operation order are 4, 6, 8, 12. Intersection box (0,-86.512562,100,173.025124)
  differs from the ideal-circle prediction. `set_{union,intersection,subtracting,symmetricDifference}_{half_plane,circles}`.
- U46. All four subtraction slivers are nonempty, including nano whose
  box width rounds to zero in the ordinary numerical record.
  `set_subtracting_sliver_nano` records `widthInBillionths` = 94.991229 and
  `widthBits` = `3e797fbf60000000`. The retained width is approximately
  9.4991229e-8 points, about 95 times the 1e-9 displacement. Thus the nano
  subtraction preserves a sliver but its width differs from exact set geometry.
  Union has four lines for nano and micro,
  three for milli and tenth; scaled overlap retains the topology at both sizes.
  `set_{union,subtracting}_sliver_{nano,micro,milli,tenth}`,
  `set_{union,intersection,subtracting,symmetricDifference}_scale_{small,large}`.
- U47. Union with the NaN or null operand yields normalized A; infinite
  operand gives the finite extreme rectangle. `set_union_{nan,null,infinite}`.

### Line operations, components and flattening

- U48. Crossing yields the interior segment and two exterior pieces in
  receiver traversal order; reversing reverses the lists. Wholly inside or
  outside keeps only the corresponding operation's segment.
  `clip_{lineIntersection,lineSubtracting}_{cross,reverse,inside,outside}`.
- U49. Intersection is the predicted open corner. Subtraction joins round
  the original start, from (50,100) through (0,100), (0,0), (100,0) to
  (100,50). `clip_{lineIntersection,lineSubtracting}_closed`.
- U50. Kept wholly inside/outside closed subpaths retain close, but their
  equality records are false. `clip_{lineIntersection,lineSubtracting}_{closed_inside,closed_outside}`.
- U51. Side and extended side are entirely excluded from intersection,
  retained by subtraction; corner touch alone also has empty intersection.
  `clip_{lineIntersection,lineSubtracting}_{side,extended_side,corner}`.
- U52. Winding keeps 0–100, even-odd keeps 0–25 and 75–100; subtraction
  retains complementary intervals. Repeat and self-crossing paths retain
  traversal and crossing without normalization (repeat subtraction includes
  a zero-length piece at x=100). `clip_{lineIntersection,lineSubtracting}_{nested_winding,nested_evenOdd,repeat,self_crossing}`.
- U53. Circle halves retain two cubics each. Quadratic halves become one
  cubic each, meeting at (50,50). Circle mask cuts straight line at ±100.
  `clip_{lineIntersection,lineSubtracting}_{circle,quadratic,mask_circle}`.
- U54. All four degenerate cases produce empty for both operations, including
  subtraction with empty or line mask. This last result contradicts E3's
  complementary clipping expectation; U48–U53 support it for the area masks.
  `clip_{lineIntersection,lineSubtracting}_{empty_left,empty_right,move,mask_line}`.
- U55. Disjoint yields two components, A first; single yields one normalized
  rectangle unequal to A. Empty, move and line yield zero.
  `components_{disjoint,single,empty,move,line}`.
- U56. Same direction winding gives one solid component; the other nested
  cases give one component with hole. Island yields two, island first then
  outer with hole. `components_nested_{same,opposite}_{winding,evenOdd}`,
  `components_island`.
- U57. Overlap and side touch merge; corner touch gives two (upper right
  first); crossing splits right then left; disjoint circles give two
  four-cubic normalized components. `components_{overlap,side,corner,crossing,circles}`.
- U58. Circle thresholds 10, 1, .1, .01 give 8, 32, 128, 256 lines with
  deviations from the ideal circle 7.612047, .50423, .031942, .019694.
  The last exceeds its threshold, so the ideal-circle error bound is refuted;
  the original Bézier is the curve to which the candidate rule applies.
  The revised probes sample the original path’s Bézier elements at
  512 equal parameter intervals per curve and record the maximum sampled
  distance to the nearest output line segment, including closing segments.
  The `sampledBezierDeviation` values are respectively 7.638132, .511826,
  .032592 and .008173. Each is below the corresponding threshold.
  This measures a lower estimate of the maximum geometric deviation; a value
  above threshold disproves the bound, while a smaller value does not prove
  it over all parameter values. Threshold 10
  retains the four original joints. `flatten_circle_{ten,one,tenth,hundredth}`.
- U59. Quadratic gets 8 and 32 lines, cubic 16 and 64, at thresholds 1 and
  .1. Recorded vertices occur at uniform parameter subdivisions for these
  curves. Straight cubic still gets four lines, small circle four. The
  sampled Bézier deviations for the quadratic are .757924 and .048733, and
  for the cubic .292966 and .018311, in threshold order. The small circle
  at threshold 10 gives .292893, and the straight cubic at threshold 1 gives
  0.0. All six measurements are below their thresholds. Together with U58,
  these observations support the candidate flattening rule when distance
  is measured from the original Bézier, within the sampled parameter values.
  `flatten_{quadratic,cubic}_{one,tenth}`, `flatten_{straight,small_circle}`.
- U60. Square retains rectangle status and elements but records false equality;
  open, final move and empty paths record true equality. Circle thresholds
  zero, negative, NaN and infinity produce respectively 524288, 32, 4 and 4
  lines, all closed. `flatten_{square,open,move,empty}`,
  `flatten_threshold_{zero,negative,nan,infinite}`.
- U61. Overlap, contained, equal and winding hole cases are true in both
  orders. Disjoint, side or corner touch, overlapping boxes alone, crossing
  lines, across and inside line, move, one or both empty, and even-odd hole
  cases are false in both orders. All three tiny overlaps are true and their
  corresponding separations false. `meeting_{overlap,contained,equal,hole_winding,disjoint,side,corner,box_overlap,crossing_lines,across,inside_line,move,empty,both_empty,hole_evenOdd,tolerance_nano,tolerance_micro,tolerance_milli}`.
- U62. Stroke and union preserve the recorded operands through the operation,
  and the result records before and after later mutations agree.
  `independence_{stroke,union}`.

### Order of an answer

What the goldens of U63–U69 record, with the older ones of U29–U47. "Top", "lowest", "above" and
"below" go by y; "left" and "right" by x.

- Start and direction of the input do not matter. Outlines have positive signed area, holes negative
  (`order_start_convex_quadrilateral`, `order_start_concave_turns`).
- A contour starts at the vertex after the right end of the leftmost run of its lowest vertices, going
  its own way; a run is one vertex or vertices joined by horizontal lines. So a rectangle starts at its
  top right corner and a rectangular hole at its bottom left
  (`order_start_convex_{quadrilateral,flat_sides}`, `order_start_concave_{shapes,turns}`,
  `order_merged_squares_{high,low}`, `order_crossing_{triangles,bowtie}`). `normalize_curve_quadratic`
  and `set_intersection_half_plane` record the line counts this start gives curved contours.
- Contours come with the higher top first. Level ones come in the order of the input, receiver first,
  and two that lie on one input segment from the left (`order_contours_{two_apart,several}`,
  `order_touching_square_corners`, `order_crossing_bowtie`, `components_corner`).
- Where the input paths cross at a point two contours share, they are one contour if one region there
  lies wholly above the point and the other wholly below it, a ray to the left counting as above and
  one to the right as below; otherwise they stay two. Along a curve the ray is the tangent
  (`order_crossing_{triangles,bowtie}`, `order_merged_squares_{high,low}`,
  `normalize_star_evenOdd`, `set_symmetricDifference_nested_evenOdd`,
  `set_symmetricDifference_half_plane`). Where an input path turns at the point, contours stay as the
  clipping leaves them (`order_touching_other_shapes`, `apexAlongY`, `holeOnCorner`). So they do
  where a horizontal ray meets a slanted one, which no golden records.
- A nonempty answer is unequal to a built path with the same elements (U29, U34, U39).
- `componentsSeparated` keeps this order among outlines of one depth.

Not covered by a rule; the goldens record it and the target differs:

- Operands with collinear sides that overlap, a shared side or a sliver (`order_shared_{full_side,
  partial_side,sliver_sides}`): the start and the repeated points differ from case to case, and a
  union and a symmetric difference of the same region can differ.
- A point where an input side inside the region meets a horizontal side of the answer is kept at the
  lower side of the nested squares cut by a horizontal band and dropped at the upper one
  (`order_straight_side_points`). One arrangement does not say what decides it.
- A contour with two separate lowest runs: a notched polygon alone starts after the leftmost
  (`order_start_concave_shapes`, `opensLowY`), the same shape left by a subtraction and a hole of a
  union after the rightmost (`order_straight_side_points`, `lowY`). The target takes the leftmost.
- A hole that touches its outline at two corners where both turn (`holeTwoCorners`) is recorded as one
  contour, which the clipping does not give.

## Implemented rules

Read from the goldens named above; where they stop, the choice is Nashi's and is listed under
"Not probed".

- Stroke outline (U3–U9, U15): per subpath, the left offset of the segments forward, the end cap, the
  left offset of the reversed segments, the start cap, close. A closed subpath gives two contours;
  the second begins before the closing join. An inner join is a line to the next offset's start,
  through the vertex when both segments are shorter than half the width times the tangent of half the
  turn (`outline_wide_rect`; SwiftUI/PathBuilding `stroked_lines`: with one short segment, first or last, `CGPath` has no vertex). At a reversal only the backward side takes the join.
- A segment of no length gives the dot of U12; zero-length cap lines stay (`outline_width_zero`).
- A stroked or dashed copy is not `isEmpty` without elements (`outline_degenerate_empty_butt`,
  `pattern_degenerate_empty`), and unequal to a built path with the same elements
  (`pattern_lengths_empty`).
- Dashes keep lines and curves as such (`pattern_cubic`, `pattern_circle`). Every dash of no
  length is 2^-16 long, the gap after it shorter by as much (`pattern_lengths_zero_dash`, whose five
  dashes of [0, 20] each end .000015 past their start).
- Flattening (U58–U60): a curve of degree d becomes n chords at equal parameter steps, n the least
  power of two with n² · |threshold| ≥ d(d−1)/8 · M, M the longest second difference of the
  control points. A NaN or infinite threshold gives n = 1, zero gives n = 2^17
  (`flatten_threshold_zero`). A recognized rectangle stays one, without the builder's equality.
- Set operations (U29–U47, U63–U69): Clipper2 (ADR-0289) on each curve cut at equal parameter steps into
  chords: a power of two, at least 16, with n² · 1/4 ≥ d(d−1)/8 · M as in U58. Vertices carry tags
  naming their chords, and a run of edges on one curve becomes that part of the curve. Where curves
  cross, the point is where their chords cross; the part keeps the inner control points it has
  between the two parameters read from the chords, and only its ends move to the crossing. Two lines
  cross exactly. A segment right after a close starts a contour at the closed subpath's start that
  goes on through its last point to the segment ("Observed by the fuzzer"). Open subpaths are closed,
  contours with non-finite points left out (U42, U47).
  Quadratics come out as cubics (U34), collinear lines as one. The line back to a contour's start is
  left to the close. Start, order and contact of contours follow "Order of an answer". A rectangle in
  an answer satisfies `isRect`. `intersects` is true where the intersection is not empty (U61).
- Line operations (U48–U54): the parts of each segment inside the normalized mask, by Clipper2 on
  chords within a millionth of the operands' size, with the mask normalized on the same chords,
  in the receiver's order; `lineSubtracting` keeps the rest, and a part along a straight side of the
  mask is outside. A closed subpath left whole stays closed, a cut one goes on through its start.
  A mask without area gives an empty path for both. `contains` does not count the lines of the open
  subpaths of such a result (`clip_lineIntersection_cross`), and the result is unequal to a built
  path with the same elements (`clip_lineIntersection_inside`).
- Components (U55–U57): the contours of the normalized path, each outline with its holes; deeper
  outlines first, then in the order of the answer.

## Observed by the fuzzer

Oracle answers recorded as the fuzzer's regression cases by commit c7a50c93a0; the cases named here
are not in the tree. They hold for the area operations; the line operations are not observed. The
two rules are held on paths of the same form by `Sources/ObjCRuntime/Tests/Programs/PathSets`.

- Where curves cross, the answer is that of the chords: `s1000`, `s1002`, `s1011` (16 chords on arcs
  of radius 7 to 96) and `s1004` (32 chords on a cubic whose longest second difference is 225). Its
  box agrees to 1e-5 only when the cut part keeps its inner control points. The golden of
  `set_intersection_circles` agrees with 16 chords.
- A segment right after a close: `s1006`, `s1013` and `s1015` agree with the contour that runs from
  the closed subpath's start through its last point to the segment.

Three cases do not agree, and no rule is taken from them:

- `s1003` (a line after a rectangle, even-odd): the simulator's box is that of the rectangle; the
  target's reaches the line's end. The containment answers agree.
- `s1012` (a cubic after a rectangle, winding): the simulator's box reaches x = 69, the cubic's
  first control point; the target's ends at the curve, 137.85 from x = -99.
- `s1009` (a quadratic after a rectangle, intersected with a rectangle away from it): the simulator
  answers a box from x = 3, the last point before the close, to where the line from there to the
  control point meets the other rectangle; the target answers an empty path.

## Ended the process

No recorded golden reports a process ending. The discarded infinite-phase dash
timed out, as noted in U23; no trapping precondition follows from that outcome.

## Domain to record

The answers follow from geometry and a tolerance; no table of values has to be recorded whole. The one
list without a rule known beforehand is the number of lines per curve in U58 and U59: each recorded number
stands for its input only.

## Not probed

- How exactly the offset curves and the cut curves are approximated beyond the points of U10, U27 and
  U45: the whole element lists, with bits, would settle it.
- Paths with very many elements, very long dash patterns, and thresholds above 0 and below 1e-3: their
  cost is not bounded by anything documented.
- Whether SwiftUI's `Path` operations give the same results: that belongs to SwiftUI.
- Offset curves beyond U10: the target's subdivision is its own.
- Stroking with a cap or join that has no name, and dashing a segment into more than 2^20 periods:
  the target traps as unimplemented. It does so too for an infinite dash phase, a negative phase
  with a pattern of infinite length, and a segment whose length overflows.
- The most chords for a positive threshold: the target stops at 2^17 per curve, as for zero.
- `copy(using:)` with an infinite transform: only NaN is recorded to give nil.
- The start, order and contact of contours that hold curves: whole element lists of merged, separate
  and self-crossing curved contours, with lowest points at and between their joints, would settle it.
- Contours that touch where a horizontal side crosses a slanted one: a self-crossing quadrilateral
  with one horizontal and one slanted side through the point, in each mirror image, would settle it.
- Level contours from several input segments, holes of several outlines, and a top that is a crossing
  point: further arrangements of U67.
- The cases listed as not covered under "Order of an answer".
- The number of chords: inputs that separate a threshold of 1/4 path unit from one relative to the
  size, such as two circles of radius 1, 1000 and 10000 intersected, with element bits; whether a
  quadratic is cut as itself or as the cubic it becomes; and the most chords of one curve (the
  target stops at 4096).
- A segment right after a close: whole element lists of `normalized` of a rectangle followed by one
  line, one quadratic and one cubic that cross it and that stay outside it, under both rules.
- Set operations on curves that nearly touch or nearly coincide: boxes, counts and containment of a
  circle with itself turned by 1e-9 and 1e-3, and with a circle tangent to it.
- Components: the order of several holes and of components beyond the arrangements of U55–U57, and
  contours that touch a side at one point.
- `contains` on the lines of open subpaths of an area operation's operand or of a `lineSubtracting`
  result with several pieces.
- Infinite dash phase on a 100-point line with lengths [30,10]: the oracle timed out,
  so the probe was discarded. No numerical result is recorded.
- The exact continuous maximum deviation of each original Bézier from the
  flattened chords between the sampled parameter values of U58–U59.
- Use from several threads.

### Asked for by the target build

Seven recordings asked for on 2026-12-21. None is added: the item that builds the area on the target
(`fix CoreGraphics/PathDerivedOnTarget`) adds and changes no probe. What the goldens hold now and
what a later probe item would record:

- Containment on several open subpaths (`pattern_closed`, `pattern_corner`): the behavior is that of
  `CGPath.contains(_:using:)`, owned by `CoreGraphics/CGPath`, whose `containment_open_triangle` has
  one open subpath. Not recorded: two or three open subpaths whose closing chords change the answer,
  under both rules, with the open one first, in the middle and last. Until then "open subpaths count
  as closed" is not established for several subpaths.
- Stroked curves: element lists with bits of one quadratic, a cubic, a cubic with an inflection and
  the cusp cubic, at two or three widths. U10 has counts, boxes and containment only.
- Dashed curves: `pattern_cubic` and `pattern_circle` hold whole element lists, without bits, of one
  cubic with [40, 20] and of a circle with [100, 100]. Not recorded: one long cubic and one quadratic
  with several short dashes, to determine the measure of arc length.
- Components: whole element lists of circles (`components_circles` has counts and boxes), of a convex
  polygon other than a rectangle and of a concave one, of three disjoint contours in several input
  orders and places, of an outline with two holes, and of a contour touching another's side at one
  point.
- Zero dashes: `pattern_lengths_zero_dash` records all five dashes of [0, 20], four of them away from
  the subpath's start, each of recorded length .000015. Not recorded: a nonzero phase that lands on a
  zero dash.
- `copy(using:)` with a transform holding an infinite component: whether the result is nil.
  `transform_infinite` has an infinite path under the identity.
- `flattened(threshold:)` with a positive threshold calling for more than 2^17 chords on one curve,
  such as 1e-9 on a quarter circle of radius 100: the number of lines. A probe of it has to bound its
  cost, since `flatten_threshold_zero` already gives 524288 lines on the whole circle.

## Holdout coverage

Alternate inputs sample transformed copies, the stroke caps and joins, degenerate
and curved stroke outlines, transform order, dash phases and patterns, closing
and curved dashes, normalization of open and self-crossing paths and nested
rectangles, Boolean operations on overlapping, separate, contained, touching and
curved regions, clipping lines and closed and curved paths, component separation,
flattening and the intersection predicate. Each behavior has a public counterpart.
