<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/CGPath

Spec memo for `CGPath` and `CGMutablePath` as values, apart from drawing (PROMPT.md §7.6, a baseline
area: nothing under `Sources/`). "Documented behavior" is an own-words summary of the cited pages.
"Candidate rules" is Nashi's own derivation, to be checked. This area has no golden yet; the only
oracle answers here are those cited from `BitmapContext.md`.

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

- The element types and the closure types have `"area": "CoreGraphics/CGPath"`.
- The entries of `CGPath`, `CGMutablePath`, `CGPathFillRule` and all their members stay under
  `CoreGraphics/BitmapContext`, which landed the type entries first: a type's entries are kept in one
  area (DECISIONS.md, 2026-12-14, Decision (2)). The 22 members added here name a compile probe of this
  area; the older ones keep theirs in `BitmapContext`, and need no second one.
- `CGMutablePath` is now transcribed whole. `CGPath` is not: the derived paths are still missing.
- The pages of the element and closure types name platforms without a version, so `availability` is
  empty. `CGPathElementType.rawValue` has no page of its own and carries `requirementOf`.
- [ty] also lists `SendableMetatype`, left out as for the other enumerations.
- [P] and [M] list `Equatable` and `Hashable`, not `Sendable`.

Not in this area:

- `copy(using:)`, `copy(strokingWithWidth:...)`, `copy(dashingWithPhase:...)` and the operations from iOS 16:
  `CoreGraphics/PathDerived`.
- `typeID`, and the C functions: `docs/known-gaps/CoreGraphics/CGPath.md`.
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

## Candidate rules

To compare the recordings with; none is an oracle answer.

- Arc of sweep `s`, radius `r`: each cubic covers an angle `a` of at most a right angle, with handles of
  length `(4/3) * tan(a/4) * r` along the tangents. For a quarter this is 0.5522847498307935 `r`. Other
  constants in common use are 0.5519150244935106 (least radial error) and the rounded 0.552285.
- Rounded rectangle: one cubic per corner with that constant, one line per side.
- Extremes of a curve: where the derivative of a coordinate is zero inside the segment.
- Containment: open subpaths count as closed, as they do in a fill.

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

Declarations
- U1. `apply(info:function:)`: is the function type a C function pointer (a literal that captures a local
  does not compile) or a closure? Bind a non-capturing literal to `CGPathApplierFunction` and pass it.
  Is the block of `applyWithBlock` non-escaping, as its page prints it: pass a function's non-escaping
  parameter on. Does `info` arrive as the same pointer, and does nil arrive as nil?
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
  process ends; then both boxes, `contains` and `isEmpty`.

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
  Also a sweep of `.pi/2 + 1e-9` and `.pi/2 - 1e-9` (does a tiny last curve appear?).
- U24. Handle length for `.pi/6` and for 67.5 or 90 degrees, with bits, against the candidate formula.
  End points with bits: against `cos` and `sin` of the angle times the radius plus the center.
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
  corner, and a right turn as well as a left turn.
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
  side; a side drawn as a straight curve; a corner off by 1e-9.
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
- U44. Boxes of a line (zero height), of a path whose last subpath is a move, and of a rotated rectangle.

Containment
- U45. Boundary of the rectangle (0, 0, 10, 10): the four corners and the middles of the four sides, for a
  counterclockwise and a clockwise path, under both rules. Also 1e-9 inside and outside each side.
- U46. Two nested rectangles with the same and with opposite directions, two overlapping ones, and a
  five-pointed star drawn in one stroke: the center and the arms, under both rules.
- U47. An open triangle (closed for the test or not), a line only, a move only, an empty path.
- U48. Curves: the circle of radius 100, along 45 degrees at radii 99, 99.9, 99.99, 100.01, 100.1 and 101;
  and the bulge of the quadratic of U42 at (50, 49.9), (50, 50.1) and (50, 75). How finely is the curve
  followed?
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
  for each equal pair.
- U55. Different: start corner, direction, closed or not, one extra final move, line against straight curve.
- U56. Tolerance: one coordinate apart by one step, by 1e-12, 1e-9, 1e-6 and 1e-3; `0.0` against `-0.0`;
  NaN against NaN in two paths, and in one path compared with itself.
- U57. A path compared before and after it is changed, and used as a key of a set beside an equal copy.

## Not probed

- Changing a path from within its own `apply`, and reading an element's points after the callback:
  nothing documents either, and the answer could depend on memory.
- Use from several threads.
- A path reached through `as? CGMutablePath`: the cast between such types is decided by the compiler.

## Holdout coverage

The alternate inputs exercise moves and consecutive moves, lines and curves,
closing and continuing, the rectangle, ellipse and rounded rectangle builders,
angle and tangent arcs, transformed additions and appending, rectangle
recognition, bounds, containment, mutable copies and equality. Each observation
has a counterpart in the public set. The oracle has not run these probes yet.
