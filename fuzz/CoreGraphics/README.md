<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics differential fuzzer: geometry and path construction

See the [shared format and commands](../minimize/README.md).
Run the Linux side for seeds 0 through 999 with
`tools/conform --fuzz CoreGraphics --seeds 0 1000`.
The differential command is `fuzz/CoreGraphics/run --seeds 0 999`.

The generator uses SplitMix64 independently for every seed. A case is its 24
geometry operations followed by a path sequence and by set operations, drawn
from a second and a third stream of the seed so that neither changes what comes
before. Each geometry
operation has fresh operands and no dependency on prior operations. A path
operation works on the case's path, which starts empty, and is valid on any
path, so removal of any operation preserves a runnable case. The format 1 operation objects contain
`op` and `values`, an array of finite decimal strings. Strings retain the
small magnitudes through ProbeKit's six-place output rounding. Generated
coefficients include zero, negative zero, positive and negative fractions and
integers, independently multiplied by scales from 1e-150 through 1e150.
The integer constructor experiment uses signed integers through ±1,000,000.
Equality experiments also choose identical operands half the time before the
transform identity substitution. Containment sometimes uses identical rectangles
and their stored origin as the point. The transform experiment sometimes uses
the identity as its first operand.

Results use ordinary numeric components. In the geometry operations, finite
nonzero magnitudes below 1e-6 are represented as a signed binary significand and exponent pair to preserve
small results. Path coordinates (elements, current point and boxes) are of
ordinary size and are always plain numbers, so that the comparator's tolerance
applies to their rounding noise. Nonfinite results use ProbeKit's normal representation.
Hash values are compared within a single execution only. The API scope and
behavior are established by the public probes and observations in
[Geometry](../../docs/spec/CoreGraphics/Geometry.md) and
[CGAffineTransform](../../docs/spec/CoreGraphics/CGAffineTransform.md).

| Operation | Operand count | APIs/results | Case share |
|---|---:|---|---:|
| point | 4 | CGPoint default, zero, component mutation, CGFloat/Double initializers, equality, equalTo, hashing, coding, debug description, mirror labels | 100% |
| size | 4 | CGSize default, zero, component mutation, CGFloat/Double initializers, equality, equalTo, hashing, coding, debug description, mirror labels | 100% |
| vector | 4 | CGVector default, zero, component mutation, CGFloat/Double initializers, equality, hashing, coding, debug description, mirror labels | 100% |
| rect | 8 | CGRect default, zero, null, infinite, origin/size mutation, initializers, equality, equalTo, hashing, coding, debug description, mirror labels | 100% |
| integerConstruct | 4 | Integer initializers of CGPoint, CGSize, CGVector, CGRect | 100% |
| rectBounds | 4 | min/mid/max X and Y, width, height, isEmpty, isNull, isInfinite, standardized, integral | 100% |
| rectContains | 10 | contains rectangle and point | 100% |
| rectInset | 6 | insetBy | 100% |
| rectOffset | 6 | offsetBy | 100% |
| rectUnion | 8 | union | 100% |
| rectIntersection | 8 | intersection, intersects | 100% |
| rectDivide | 5 | divided at distance from each of the four edges | 100% |
| transform | 12 | CGAffineTransform default, identity, labeled/unlabeled initializers, component mutation, isIdentity, equality, hashing, coding | 100% |
| transformConstruct | 3 | rotation, scale and translation initializers | 100% |
| transformConcat | 12 | concatenating | 100% |
| transformInvert | 6 | inverted | 100% |
| transformRotate | 7 | rotated | 100% |
| transformScale | 8 | scaledBy | 100% |
| transformTranslate | 8 | translatedBy | 100% |
| transformComponents | 6 | initialize from scale, shear, rotation and translation components | 100% |
| transformDecompose | 6 | decomposed, including all component getters | 100% |
| pointApply | 8 | CGPoint.applying | 100% |
| sizeApply | 8 | CGSize.applying | 100% |
| rectApply | 10 | CGRect.applying | 100% |

## Path sequences

A sequence starts with a move, rectangle or arc, adds up to three operations,
asks a query (one case in four), adds up to three more and ends with a query.
`t` is a six-value transform: the identity half the time, else a translation,
scale, reflection, quarter turn, rotation by 30 degrees or shear.

| Operation | Operands | API |
|---|---|---|
| pathMove, pathLine | x, y, `t` | move(to:), addLine(to:) |
| pathQuad | control, end, `t` | addQuadCurve |
| pathCubic | control1, control2, end, `t` | addCurve |
| pathClose | none | closeSubpath |
| pathRect | x, y, width, height, `t` | addRect |
| pathArc | center, radius, start, end, clockwise (0 or 1), `t` | addArc |
| pathRelativeArc | center, radius, start, delta, `t` | addRelativeArc |
| pathTangentArc | first leg, second leg, radius, `t` | addArc(tangent1End:tangent2End:) |
| pathTransform | `t` | replaces the path with mutableCopy(using:) |
| pathQuery | six points | applyWithBlock, isEmpty, currentPoint, boundingBox, boundingBoxOfPath, contains |

A building operation records the current point. A query records the elements
(type raw value, then coordinates), `isEmpty`, `currentPoint`, both boxes, and
for each point the answers of both fill rules, winding first. A point closer
than one unit to an edge of the fill (open subpaths closed, curves cut into 64
chords of the reported elements) records `"near"` instead, so containment is
never compared at an edge. The interpreter decides this at run time, so it holds
for a minimized sequence too.

The generator makes no clockwise `pathArc` whose end exceeds a start other than 0
by whole turns: it turns such an arc counterclockwise. On the simulator a
clockwise arc from -5π/3 to π/3 ends the process with the assertion
`start >= end` (seeds 238 and 804 before the exclusion).

The legs of a tangent arc are relative: the first tangent point is the current
point, taken back through `t`, plus the first leg, and the second is that point
plus the second leg. The generator turns the second leg by 45, 90 or 135 degrees
from the first, which keeps the lines away from collinear.

Coordinates are integers from -100 through 100 (query points -70 through 70),
radii 1 through 60, angles multiples of pi/12 (start and end within two turns
either way, delta too). The interpreter refuses a path operand beyond 1e6 in
magnitude, an angle beyond 100, and a direction other than 0 or 1.

## Set operations

After the path sequence a case sets its path aside with `pathKeep`, which starts
an empty current path, builds a second path (a move, rectangle or arc, then up to
three of line, quad, cubic, close, rect, arc and relative arc) and has two set
operations, each drawn evenly from the seven. The first operand is the path set
aside and the second the current one. `pathNormalized` and `pathComponents` take
the current path alone and stand half the time before `pathKeep`. The one operand
`rule` is 0 for winding or 1 for even-odd. Removing `pathKeep` leaves the first
operand empty, so every subsequence stays runnable.

| Operation | Operands | API | Case share, seeds 0...999 |
|---|---|---|---:|
| pathKeep | none | keeps the path, starts an empty one | 100% |
| pathUnion | rule | union(_:using:) | 26.8% |
| pathIntersection | rule | intersection(_:using:) | 25.6% |
| pathSubtracting | rule | subtracting(_:using:) | 27.5% |
| pathSymmetricDifference | rule | symmetricDifference(_:using:) | 26.5% |
| pathNormalized | rule | normalized(using:) | 26.8% |
| pathIntersects | rule | intersects(_:using:) | 25.3% |
| pathComponents | rule | componentsSeparated(using:) | 26.5% |

`pathIntersects` records the Bool. The others record what does not depend on the
order of vertices or contours: for each of 64 points (x and y each -87, -62, -37,
-12, 13, 38, 63, 88, by rows) whether it lies inside the answer by the winding
and by the even-odd rule, the tight box of the answer (`boundingBoxOfPath`), and
whether it is empty. For `componentsSeparated` a point is inside when any
component contains it, the box is that of all of them, and empty means that none
has an element; their number is not recorded. A point closer than one unit to an
edge of an operand's fill records `"near"`, by the rule of `pathQuery`: the edges
of an answer lie on those of its operands, one unit is far beyond what flattening
moves them, and both sides compute the rule from the operands' elements. The
self-check requires the case shares above and that, for each operation, some
but fewer than a twentieth of its points are left out.

## Refusals and exclusions

The input decoder refuses missing and nonfinite operands, incorrect arities,
a fill rule other than 0 or 1, unknown operations and invalid or duplicate case identifiers before executing
any case. Only finite inputs are generated, although operations may produce
nonfinite outputs. One exclusion the simulator trial added is stated
under "Path sequences".

No operand of `pathUnion`, `pathIntersection`, `pathSubtracting`, `pathSymmetricDifference` or
`pathNormalized` has a line, quadratic or cubic that follows a close without a move between them
(`pathClose` and `pathRect` close; `pathArc`, `pathRelativeArc` and `pathTangentArc` begin with a
line). The generator marks these operations with `"reopen": true`, and the interpreter then puts a
move to the closed subpath's start before such a segment in the operands it hands over. The reason:
what the simulator answers for such a segment has no known rule ([known
gaps](../../docs/known-gaps/CoreGraphics/PathDerived.md), "Segment after a close"). The exclusion
changes an operand in 576 of the cases of seeds 0...999 (57.6%), which the self-check requires.
The path sequence, `pathIntersects` and `pathComponents` keep such paths, and so does an operation
without the mark, as in the regression cases recorded before it. The mark stays with its
operation, so it holds for a minimized sequence too.

Type-only conformances and unavailable APIs are outside the value
experiments.
