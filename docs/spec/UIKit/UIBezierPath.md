<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIBezierPath

Spec memo for `UIBezierPath` (PROMPT.md §7.6 step 2, a baseline area: nothing under `Sources/`).
Statements under "Documented behavior" are own-words summaries of the cited pages. The oracle has not
run for this area: everything under "Unspecified" is a question, not an answer.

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

- `init(CGPath:)` and `init(ovalInRect:)` have no entry: `docs/known-gaps/UIKit/UIBezierPath.md`.
- `CGLineCap` and `CGLineJoin` belong to `CoreGraphics/Stroke`; `CGPath`, its elements and
  `applyWithBlock(_:)` to `CoreGraphics/CGPath` and `CoreGraphics/BitmapContext`; `CGBlendMode` to
  `CoreGraphics/BitmapContext`; the renderer and its format to `UIKit/UIGraphicsImageRenderer`;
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

## Unspecified: confirm with a probe

Where the documentation answers, the probe still checks it; the sentence then gives the documented answer.

Elements of the initializers
- Q1. The exact elements of `init(rect:)` for (10, 20, 30, 40): whether the last side is a line element
  or only the close. Also for width -30 and height -40 (standardized, or walked from the given origin),
  width 0, `.null` and `.zero` (empty path, or a degenerate rectangle).
- Q2. Direction of each shape, read from the order of the elements: [rect], [oval], [round] and [corners]
  say clockwise, [rev] says counterclockwise for a rectangle. The shapes of [BC], counterclockwise with y
  up, are clockwise on screen when the same coordinates are drawn with y down.
- Q3. `init(ovalIn:)` for (10, 20, 60, 40) and for a square: the starting point, the number of curves and
  their control points to 1e-6, and whether the path ends in a close. Also a negative size and width 0.
- Q4. `init(roundedRect:cornerRadius:)` in (10, 20, 200, 160) with radius 20: the elements. They show
  whether a corner is a quarter circle leaving the side at distance 20, as `CGPath` makes it [BC], or
  another curve that starts elsewhere on the side.
- Q5. How that shape changes as the radius grows, for (0, 0, 100, 100) and radii 10, 25, 30, 35, 40,
  49, 50, 51 and 80: whether one formula holds up to the clamp, and what 50 and 80 give (documented: the same).
  And for the oblong (0, 0, 200, 60) with radii 15, 25, 30 and 90: whether the clamp uses the shorter side
  for both directions (circular corners) or each side its own half.
- Q6. Radius 0 (plain rectangle elements, or degenerate curves), radius -10, and a rectangle of negative size.
- Q7. `init(roundedRect:byRoundingCorners:cornerRadii:)` in (10, 20, 200, 160): the elements for each
  single corner, for `[.topLeft, .bottomRight]`, for `.allCorners` and for `[]`, with radii 20 by 20. Whether
  `.allCorners` gives the elements of Q4. Which corner of the drawn shape each constant names.
- Q8. Unequal radii 40 by 15: whether both are used (elliptical corners) or only one, and which. Radii
  120 by 30 in the same rectangle, with halves 100 and 80: clamp per axis or proportional
  reduction. Radii with one component 0, and negative ones.
- Q9. The raw values of the five `UIRectCorner` constants, recorded whole: nothing generates them. Whether
  `allCorners` equals the union of the four, and whether `init(rawValue:)` keeps unknown bits (`1 << 8`).

Arcs
- Q10. The elements of `init(arcCenter:...)` at (50, 60) with radius 40 for 0 to π/2, 0 to 3π/4 and
  0 to 2π, both directions: how the sweep is divided into curves (one per quarter turn and a rest, or
  equal parts) and the control points. Whether the full circle is closed by an element (documented: open).
- Q11. Angles that need reduction: 0 to -π/2 and π/2 to 0 clockwise, 0 to 3π, -π to 3π, 2π to 0, in both
  directions, and equal angles (nothing, a move alone, or a circle). Each recorded by elements and current point.
- Q12. Radius 0, and radius -40 (as 40, as the opposite side of the circle, or nothing).
- Q13. `addArc` when the current point is elsewhere: whether a line element goes to the start of the
  arc. When it is exactly the start: whether a line of length 0 appears. On an empty path: whether it starts with
  a move or does nothing, as a line does.
- Q14. `addArc` right after `close()`: which point the connecting line leaves.

Building and state
- Q15. `addLine`, `addCurve` and `addQuadCurve` on an empty path: elements, `isEmpty` and `currentPoint`
  afterwards (documented: nothing happens).
- Q16. Two `move(to:)` in a row, and a `move(to:)` at the end: whether the elements keep each move.
- Q17. `close()` on an empty path, after a lone move, twice in a row, and on a subpath whose last point
  already is the first.
- Q18. After `close()`: `currentPoint` (documented: the first point), and whether a following
  `addLine(to:)` inserts a move element before its line.
- Q19. `addQuadCurve` stays quadratic in `cgPath`, or is raised to a cubic.
- Q20. `removeAllPoints()`: whether `isEmpty`, `currentPoint` and `bounds` are those of a new path, and
  whether line width, cap, join, miter limit, flatness, fill rule and dash survive.
- Q21. `append(_:)`: the elements for a rectangle appended to an open line, with the current point
  after it; an empty argument; the receiver itself as the argument. Whether any attribute of the argument
  is taken over.
- Q22. `reversing()` of a rectangle, of an open polyline, of a cubic and a quadratic curve (control
  points exchanged), and of two subpaths, one closed and one open: the elements. They show the starting point
  of the reversed closed subpath and whether the order of the subpaths is kept or turned round too.
- Q23. `reversing()` of an empty path, of a lone move, and of a path that goes on after `close()` without a
  move. Whether the new path has the attributes of the old, dash included.
- Q24. `apply(_:)` with a translation, a scale of unequal factors, a rotation and a scale of 0 on one
  axis: elements, `currentPoint`, `bounds`. On an empty path too. Line width and dash after a scale of 2
  (documented effect is on points only).
- Q25. `copy()`: equal elements, all attributes kept, and independence in both directions.
- Q26. `==` and `hash` between two paths built alike, between a path and its copy, and of a path with
  itself: by identity or by value. Record the equality of the hashes, never a hash.

Reading
- Q27. `bounds` of an empty path (zero, or null with infinite origin), of a lone move at (30, 40), of a
  horizontal line, of a cubic whose controls lie outside its curve (documented: included), and of a
  rectangle followed by a distant lone move (the move counted or not).
- Q28. `cgPath` read before a change and looked at after it: whether the earlier value keeps its elements.
  Whether it is a `CGMutablePath` at run time, asked with `is CGMutablePath`.
- Q29. The setter of `cgPath` and `init(cgPath:)` with a mutable path changed afterwards: no effect
  (documented for the setter). Which attributes survive the setter. Setting an empty path.
- Q30. `contains(_:)` inside an open triangle (documented false, while `fill()` paints it), and in a path
  with one open and one closed subpath.
- Q31. `contains(_:)` on each of the four sides and corners of a rectangle, and on the diagonal of a closed
  triangle.
- Q32. `contains(_:)` in the hole of nested rectangles of equal direction under both rules, and under
  nonzero with the inner one reversed. On an empty path.

Attributes
- Q33. All defaults on a path from each initializer. The stored value of 0.6 for `flatness` (as a
  `Double`, or through single precision: 0.6 and 0.60000002 differ by less than the tolerance, so
  record `flatness == 0.6` too).
- Q34. Values read back after setting `lineWidth` 0 and -3, `miterLimit` 0 and -1, `flatness` 0 and -1:
  stored, or clamped.
- Q35. `getLineDash` on a path without a dash: count and phase, and whether the array is touched.
  After `setLineDash([5, 2, 3, 2], count: 4, phase: 6)`: all three. After an odd count ([5, 2, 3]):
  3 values, or the pattern doubled. After a phase of -3 and of 30 on a length of 12: kept, or reduced.
  After `setLineDash(nil, count: 0, phase: 0)`: the dash removed or kept; and with phase 4: the phase read back.
- Q36. Whether `count` is also an input that limits what is written: a buffer of 8 marked values,
  `count` holding 2, a pattern of 4. The buffer must be as large as the pattern whatever `count` says.

Drawing
- Q37. `fill()` on an open triangle is painted; under both fill rules for nested rectangles; and
  with the line width at 20, whether the fill grows (documented: not).
- Q38. `stroke()` of a horizontal line from (30, 40) to (90, 40) at width 24: painted across the width on
  both sides of the axis; 6 points beyond an end painted for `square` and `round`, not for `butt`; 10
  points beyond it and 10 off the axis painted for `square` only (14.1 from the end, outside the half disc).
- Q39. Joins at a right angle at width 40, sampled on the outer diagonal: 17 points out on each axis only
  `miter` paints, 12 out on each `miter` and `round`, not `bevel`. And an acute angle of 30 degrees, whose miter ratio is 3.86, with limits 10, 4 and 3 (miter, miter, bevel).
- Q40. A dash of 20-10 at width 12 on a straight line with phases 0 and 15, sampled in the middle of
  dashes and gaps. Whether the pattern restarts at the next subpath; whether it goes on round a corner; what
  a pattern of odd count paints in its second round.
- Q41. A subpath of length 0 (move, and a line to the same point; move and `close()`) with width 24 under each
  cap: a dot, a square or nothing. For the square cap, sample along both axes at distances about 5, 10
  and 15, and along the diagonals, to distinguish a disk, an axis-aligned square, a rotated square and
  a smaller square.
- Q42. A translucent stroke that crosses itself: painted once at the crossing.
- Q43. `stroke()` with width 0 and width -12: what is painted at points 2 or more away from the line,
  and for -12 on both sides of the axis within the 12-point band. The pixels of the thinnest line itself
  lie on its edge and are not sampled.
- Q44. Attributes of the context against those of the path: `cgContext.setLineWidth(20)` before `stroke()`
  of a path of width 4 (documented: 4), and a dash set on the context before stroking a path without one.
- Q45. After `stroke()` with width 20 and after `fill()`, whether the line width, dash, blend mode
  and colors of the context are the former ones, seen by drawing with `cgContext` next.
- Q46. A path under construction in the context before the call: `cgContext.addRect(_:)`, then `fill()`
  of another path: whether the rectangle is painted too, and what `isPathEmpty` gives afterwards. The same
  for `addClip()`.
- Q47. A scaled and translated context: the width of the line and the dash scale with it.
- Q48. Global alpha and mode of the context: `cgContext.setAlpha(0.5)` before `fill()`, and before
  `fill(with: .normal, alpha: 0.5)`: multiplied (0.25) or replaced (0.5), as `setAlpha` replaces [BC].
  `cgContext.setBlendMode(.copy)` before `fill()` with a translucent color over an opaque background.
- Q49. `fill(with:alpha:)` and `stroke(with:alpha:)` with `.normal` and `.copy`, alpha 0.5 on an opaque and a
  translucent color over a background; alpha -0.5 and 1.5 (documented: clamped).
- Q50. `addClip()` then a fill of the whole image: the inside only; nested rectangles under both rules;
  two clips in turn (intersection); an open triangle (closed or no area); restored by `restoreGState()`.
- Q51. `addClip()` with an empty path: everything clipped, or the clip unchanged, as `CGContext` leaves
  it [BC]. Start from a restricted clip, to tell unchanged from reset.
- Q52. `fill()`, `stroke()` and `addClip()` with no current context: whether they return.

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

## Holdout coverage

The holdout samples shape construction, arc sweeps and connections, path building,
clearing, append, reversal, transforms, copying, bounds and Core Graphics path assignment,
containment, attribute storage, dash retrieval, and renderer fill, stroke and clipping.
Each behavior has a public counterpart. The protected sources are under
`conformance/holdout/`.
