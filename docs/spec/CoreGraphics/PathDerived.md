<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/PathDerived

Spec memo for the paths `CGPath` derives from a path: the transformed, stroked and dashed copies,
and the operations added in iOS 16 (PROMPT.md §7.6, a baseline area: nothing under `Sources/`).
"Documented behavior" is an own-words summary of the cited pages. "Candidate rules" is Nashi's own
derivation, to be checked. No oracle run of this area is incorporated yet: every answer to the
units U1–U62 is open.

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
- `CGPath` stays `membersTranscribed` false: `typeID` has no entry
  (`docs/known-gaps/CoreGraphics/CGPath.md`).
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
  work [stroke] [dash], the C pages to the elements of the converted path [cStroke] [cDash]. U11 and
  U25 decide.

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

To compare the recordings with; none is an oracle answer.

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

## Unspecified: confirm with a probe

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
- Use from several threads.

## Holdout coverage

Alternate inputs sample transformed copies, the stroke caps and joins, degenerate
and curved stroke outlines, transform order, dash phases and patterns, closing
and curved dashes, normalization of open and self-crossing paths and nested
rectangles, Boolean operations on overlapping, separate, contained, touching and
curved regions, clipping lines and closed and curved paths, component separation,
flattening and the intersection predicate. Each behavior has a public counterpart.
