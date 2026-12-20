<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Shapes

Spec memo for `Path` built with `addRect` and `addRoundedRect` and read back, `Shape` with `path(in:)`, `fill` and `stroke` with a `StrokeStyle`, `Rectangle`,
`RoundedRectangle` and `contentShape(_:)`. Evaluation is in [ViewCore](ViewCore.md), the general rules of size and place in [Layout](Layout.md), and Core Graphics'
own paths in [CGPath](../CoreGraphics/CGPath.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/Shapes.md).

The oracle has not run for this area. Apart from "Recorded by earlier areas", nothing below is an oracle answer.

## Scope

What must match:

- the elements and other public values of a path;
- the global frames of shapes and of filled, stroked and modified shapes, with their neighbors, in a proposed size;
- the structural snapshot, and the number of `body` evaluations after each step.

The bound is views whose updates come to rest, and ordinary sizes. The set of probes closes after the second review round.

The first app and its package `EnvironmentOverrides` use these calls ([first-app.md](../../first-app.md)): `Path()` and `Path(_:)`, `addRect(_:)`,
`addRoundedRect(in:cornerSize:)`, `stroke(_:style:)` on a path and on a rounded rectangle, with a frame around the stroked path, `StrokeStyle(lineWidth:)`,
`RoundedRectangle(cornerRadius:)` with `inset(by:)` and then `fill(_:)`, `Rectangle().hidden()`, and a type of its own that conforms to `Shape`.

`Path` holds its elements itself on the target. No member of this area may need a `CGPath` there. `Path.init(_:)` for a `CGPath` is declared and stays a trap.

## Sources

Fetched 2026-12-20, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [Path] | S/path |
| [P.new] [P.make] [P.rect] [P.cg] | S/path/init(), S/path/init(_:), S/path/init(_:)-912s7, S/path/init(_:)-3n5fl |
| [addRect] [addRR] | S/path/addrect(_:transform:), S/path/addroundedrect(in:cornersize:style:transform:) |
| [bounds] [current] [empty] | S/path/boundingrect, S/path/currentpoint, S/path/isempty |
| [desc] [each] | S/path/description, S/path/foreach(_:) |
| [cgPath] [contains] | S/path/cgpath, S/path/contains(_:eofill:) |
| [El] | S/path/element |
| [move] [line] [quad] [curve] [close] | S/path/element/move(to:), S/path/element/line(to:), S/path/element/quadcurve(to:control:), S/path/element/curve(to:control1:control2:), S/path/element/closesubpath |
| [LSC] | https://developer.apple.com/documentation/swift/losslessstringconvertible/init(_:) |
| [Shape] [path-in] [fits] | S/shape, S/shape/path(in:), S/shape/sizethatfits(_:) |
| [fill] [fill.fg] | S/shape/fill(_:style:)-5fwbj, S/shape/fill(style:) |
| [stroke] [stroke.aa] [stroke.shape] | S/shape/stroke(_:style:), S/shape/stroke(_:style:antialiased:), S/shape/stroke(style:) |
| [mirror] [role] | S/shape/layoutdirectionbehavior, S/shape/role |
| [Rect] | S/rectangle |
| [RR] [RR.r] [RR.s] [RR.size] [RR.style] | S/roundedrectangle, S/roundedrectangle/init(cornerradius:style:), S/roundedrectangle/init(cornersize:style:), S/roundedrectangle/cornersize, S/roundedrectangle/style |
| [RCS] | S/roundedcornerstyle |
| [RRS] | S/roundedrectangularshape |
| [IS] [inset] | S/insettableshape, S/insettableshape/inset(by:) |
| [SS] [SS.init] | S/strokestyle, S/strokestyle/init(linewidth:linecap:linejoin:miterlimit:dash:dashphase:) |
| [SS.w] [SS.cap] [SS.join] [SS.miter] [SS.dash] [SS.phase] | S/strokestyle/linewidth, linecap, linejoin, miterlimit, dash, dashphase |
| [FS] [FS.eo] [FS.aa] | S/fillstyle, S/fillstyle/iseofilled, S/fillstyle/isantialiased |
| [An] | S/animatable |
| [content] [content.kind] | S/view/contentshape(_:eofill:), S/view/contentshape(_:_:eofill:) |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2).

## Documented behavior

### Path

- D1. `Path()` is empty [P.new]. `Path(_:)` with a closure starts from an empty path and lets the closure add to it [P.make].
- D2. `Path(rect)` has the elements of a rectangle: a move to a corner, lines along the corners taken from `minX` and its like, and a close [P.rect]. The order of the corners is not said there.
- D3. `addRect` adds a closed subpath that starts at the "bottom-left" corner and goes counterclockwise [addRect]. The page does not say whether y grows upward or downward in this
  wording, so the first corner and the sense are E1.
- D4. `addRoundedRect` adds a closed subpath of lines and curves that starts at the middle of the right edge and goes counterclockwise [addRR]. `cornerSize` is the size of the corners.
  The style is `.continuous` unless given.
- D5. Both take a transform that is applied to the rectangle before it is added, the identity by default [addRect] [addRR].
- D6. `.circular` corners are quarter circles; `.continuous` ones have a continuous curvature [RCS]. No page gives the points of either.
- D7. `boundingRect` is the smallest rectangle around all points of the path, where the control points of curves do not count [bounds].
- D8. `currentPoint` is the last point, nil if the path has none [current]. `isEmpty` is true for zero elements [empty].
- D9. `forEach` calls its closure with each element [each]. The elements are `move`, `line`, `quadCurve`, `curve` and `closeSubpath` [El]. A line or a curve goes from the current
  point to its end point, which becomes the current one [line] [quad] [curve]. `move` ends the subpath in progress without closing it and sets the point [move].
- D10. After a close the current point is undefined, as the page of the element says [close]. D8 and E6 ask what `currentPoint` gives then.
- D11. `description` is a text from which `init?(_:)` can make the path again [desc] [LSC]. Its form is not documented.

### Shape

- D12. `path(in:)` describes the shape in a rectangle given as frame of reference [path-in]. A shape may follow that rectangle or use absolute coordinates [Shape].
- D13. A shape that is used as a view without fill or stroke is filled with the foreground color [Shape].
- D14. `sizeThatFits(_:)` (iOS 16.0) tells the size of a shape for a proposal [fits]. The page does not say what the default gives. [Layout](Layout.md) D4: shapes take all the space offered.
- D15. `fill(_:style:)` and `stroke(_:style:)` give a view of the shape filled, or its outline traced, with a style [fill] [stroke]. No page speaks of their size. Nor is it said
  that a stroke, half of which lies outside the outline, changes the frame.
- D16. In a right-to-left environment a shape's path is mirrored by default (iOS 17.0) [mirror].
- D17. `Rectangle` and `RoundedRectangle` are aligned in the frame of their view [Rect] [RR].
- D18. `RoundedRectangle(cornerRadius:style:)` and `init(cornerSize:style:)` take the corners as one radius or as a size, with `.continuous` by default [RR.r] [RR.s]; `cornerSize` and
  `style` read and set them [RR.size] [RR.style].
- D19. `inset(by:)` gives the shape inset by an amount [inset], as a value of the type's `InsetShape` [IS]. What happens to the corners is not said.

### Styles

- D20. `StrokeStyle` has a line width, cap, join, miter limit, dash lengths and dash phase [SS]. The defaults are 1, `.butt`, `.miter`, 10, no dash, 0 [SS.init]. Each can be read and set
  [SS.w] [SS.cap] [SS.join] [SS.miter] [SS.dash] [SS.phase].
- D21. `FillStyle` says whether the even-odd rule is used instead of the nonzero one [FS.eo], and whether edges are antialiased [FS.aa]. The defaults are false and true [FS].

### Content shape

- D22. `contentShape(_:eoFill:)` sets the shape for hit testing of the view, with the even-odd rule if asked [content]. The page says nothing of layout, and no probe can observe the hit testing (see "Not probed").

## Recorded by earlier areas

- `SwiftUI/Layout/rectangle_root`: a `Rectangle` at the root takes the safe area, 402 by 778 at (0, 62), and the hosting view has no child view.
- `SwiftUI/Layout/rectangle_in_stack`: between two fixed views in a `VStack` it takes the rest and stands 8 points from each.
- `SwiftUI/WitnessInventory/inset_kind_Rectangle` and `inset_kind_RoundedRectangle`: `InsetShape` is not the shape's own type in either case.
- `SwiftUI/WitnessInventory/body_kind_Rectangle`, `body_kind_RoundedRectangle`, `body_kind_Path`, `body_kind_Shape`: `Body` is not `Never`.
- Core Graphics' own path, for comparison only ([CGPath](../CoreGraphics/CGPath.md)): a rounded rectangle starts at the middle of the right side, with four lines, four cubics whose handles are
  0.5522847498 of the radius, and a close; each radius is limited on its own to half its side; a radius of zero gives a plain rectangle. Whether `Path` with `.circular` gives
  the same elements is E4.

## Declarations

- Added with entries, all trapping, for reading back: `Path.boundingRect`, `currentPoint`, `isEmpty`, `forEach(_:)`, the type `Path.Element` with its five cases; the six properties of
  `StrokeStyle`; the two of `FillStyle`; `RoundedRectangle.init(cornerSize:style:)`, `cornerSize` and `style`.
- `Path.init?(_:)` for a text was declared before as the witness of `LosslessStringConvertible`, without an entry. It has one now. It has no page of its own; the page is that of the requirement.
- The compile probes these entries name are to be written in this area: `compile_path_members`, `compile_path_element`, `compile_stroke_style_members`, `compile_fill_style_members`,
  `compile_rounded_rectangle_members`.

### Which area the entries are under

`SwiftUI/Shapes` keeps `StrokeStyle`, `FillStyle` and `RoundedCornerStyle`, which are whole for what their pages list. The types that are not transcribed whole go to areas that are not targets, with `membersTranscribed` false:

| Area | Entries |
|---|---|
| `SwiftUI/Path` | `Path`, and `Path.Element`, which is whole but nested in a type that is not |
| `SwiftUI/Shape` | `Shape` |
| `SwiftUI/InsettableShape` | `InsettableShape` |
| `SwiftUI/RoundedRectangle` | `RoundedRectangle` |
| `SwiftUI/Animatable` | `Animatable` |

`Rectangle` is under `SwiftUI/Rectangle` ([Layout](Layout.md)) and `contentShape(_:eoFill:)` under `SwiftUI/View`, both as before.

## How to observe

- A path is read by `forEach`: the kind of each element and all its coordinates, in order. Record `boundingRect`, `currentPoint` and `isEmpty` beside it. Do not go through `cgPath`.
- Use a rectangle whose origin is not zero and whose sides differ, and corner sizes whose width and height differ, so that swapped axes and a wrong first corner show.
- Mount views in a hosting controller in a window, as the probes of Layout do. Take global frames by a `GeometryReader` and a `PreferenceKey` in the background of the view. A measured background is
  itself a user of the view's size; compare within one probe the plain and the modified view.
- A shape of the probe's own, whose `path(in:)` notes the rectangle it gets, tells what the framework hands it. Record the set of distinct rectangles after the view came to rest, not the number or the order of the calls.
- No pixels are recorded. No private view or layer is looked at beyond the snapshot.

## Unspecified: confirm with a probe

### Values of a path

- E1. The elements of `addRect` and of `Path(rect)`: which corner comes first, and whether the second point differs from it in x or in y. Whether the two give equal paths. The number of elements: a
  move, three lines and a close, or four lines.
- E2. `addRect` for a rectangle with negative width or height: corners of the standardized rectangle or of the one given. For an empty one at (5, 7) of width 0 and at height 0: five elements, or none.
- E3. A transform, for both methods: a translation, a scale with different factors, and a rotation by `.pi/6`. Whether each point of the untransformed shape is mapped, with the same first corner. The alternative, the
  bounding box of the mapped rectangle, shows with the rotation. For a rounded rectangle, whether the corner size is mapped too: the scale shows it.
- E4. `addRoundedRect` with `.circular`, corner sizes (10, 10) and (20, 10) in a rectangle of 100 by 60: the first point, the sense, the kind and number of elements, the handle length. Candidates: the elements
  Core Graphics has (above), or others, such as a quadratic or an arc cut in two.
- E5. The same with `.continuous`, and without a style, which must equal it (D4). The number of curves for each corner, and where the curve begins on the side, as a multiple of the corner size. No page gives
  a rule for these points, so a table of cases is needed from which it can be read:
  - equal corners of 1, 5, 10 and 20 in a rectangle of 200 by 160, where no corner reaches the next: do all coordinates scale with the corner size;
  - in 100 by 60, corners of 15, 18, 20, 22, 25, 28, 30 and 40: the short side runs out of room first. Does the curve change step by step, at one threshold, or turn into the circular one at half of the side;
  - the same with the sides swapped, and in a square of 60, where both run out at once;
  - corner sizes (20, 10) and (10, 20): is each axis scaled on its own, or is one of the two used for both, or the circular form taken.
- E6. `currentPoint` of an empty path, after `addRect`, and after `addRoundedRect`: nil after the close (D10), the start of the subpath, or the last point before the close.
- E7. Corner sizes at the limits: zero in both, zero in one, negative, exactly half the side, more than half in one dimension and in both, for both styles. Candidates for zero: five elements of a plain rectangle, or the long form
  with curves of no length. For more than half: each dimension limited on its own, or both reduced by one factor.
- E8. `boundingRect`: of an empty path (the null rectangle or zero), of one rectangle, of two that do not touch, and of a rounded rectangle for both styles, where it must be the rectangle itself if D7 holds. Whether
  it is exact or off by rounding. After a rotation, where the corner curves make the true box smaller than that of the control points.
- E9. `isEmpty` and the element count of `Path()`, of `Path { _ in }`, and after an empty rectangle was added.
- E10. Two additions to one path: the elements are those of the first followed by those of the second, for rectangle then rounded rectangle and the reverse. A mutated copy leaves the original as it was.
- E11. `==`: for the same rectangle built by `Path(rect)`, by a closure and by `addRect`; for a rounded rectangle with corners of zero against a rectangle with the same elements; for different styles; for the same rectangles added in
  a different order. It may compare elements, or also how the path was built.
- E12. `description`: the empty path, one rectangle with whole and one with fractional coordinates, one rounded rectangle. Record the text as it is, with the separators, the order of the points of a curve, and the number of digits. Then
  `Path(description)`: whether it is non-nil, and equal in elements, also for coordinates such as 1/3, where the text may hold fewer digits.
- E13. `Path("")`, a text with an unknown letter, with too few numbers, and with more blanks than needed: nil, an empty path, or the part that could be read.
- E14. `path(in:)` and the size of a `Path` used as a `Shape`: `path(in:)` gives the path unchanged, or moved or scaled to the rectangle.

### Shapes

- S1. `Rectangle().path(in:)`: the elements of `Path(rect)`, for a rectangle with an origin other than zero, an empty and a negative one.
- S2. `RoundedRectangle.path(in:)`, for both styles and both initializers: the elements of `addRoundedRect` with the same corners, or not. Corners larger than half of the shorter side with `cornerRadius:`
  (radius 40 in 100 by 60), which may be limited as in E7 or otherwise.
- S3. `RoundedRectangle(cornerRadius: r).cornerSize`: (r, r) expected. Setting `cornerSize` and `style` afterwards changes the path.
- S4. `inset(by:)` on `Rectangle`, for 5, 0, -5, and for more than half of a side: the path in a rectangle, as that of the inset rectangle; for too much, an empty path, a path of a null or an inverted rectangle.
- S5. `inset(by:)` on `RoundedRectangle`: the same for the rectangle, and the corner radius. Candidates: unchanged; less the amount, but not below zero; scaled. Radius 10 with insets 4, 10, 15 and -4 tells them apart, for both styles.
  Insets twice in a row, 2 and 3, against 5 at once. These are the probes that the first app's filled inset needs.
- S6. The rectangle that `path(in:)` gets when the shape is mounted: origin zero and the view's size, or the place in a parent. For the plain shape, filled, stroked, as a content shape, and with a fractional size.
- S7. The default `sizeThatFits(_:)` as layout shows it: a proposal of 120 by 70, a small one, zero, and no bound in one and in both dimensions. Candidates for no bound: 10 points as a color has, or zero. For `Rectangle`, `RoundedRectangle`, a `Path`, and a shape of the
  probe's own. A `Path` may take its `boundingRect` as ideal size.

### Views made of shapes

- V1. `fill(_:)`: the frame of the filled shape against the plain one, at a given proposal, in a fixed frame, without a bound, and in both stacks with default spacing beside a fixed view (distance 8 or another). With a `FillStyle` given.
- V2. `stroke(_:style:)` with line widths 1, 4 and 20: the same frames. Candidates: the frame stays; or it grows by half of the line width on each side, or by all of it.
- V3. `Path` with absolute coordinates, as a view, filled, and stroked, in a frame of fixed size smaller and larger than its points (the form the app uses): the size is that of the proposal, or of the path.
- V4. A shape of the probe's own, plain, filled and stroked: frames as `Rectangle` has.
- V5. `RoundedRectangle(cornerRadius:).inset(by:).fill(_:)`: the frame of the view is the proposal, or less the inset.
- V6. Two shapes that share a stack: equal shares. A shape as `background` and `overlay` of a fixed view: its frame is that of the view.
- V7. The structural snapshot: plain, filled, stroked, rounded, and with a content shape. `Rectangle` alone has no child view (above).
- V8. `hidden()` on a shape, filled and not: frame and snapshot.
- V9. A shape in a right-to-left environment: frame, and the rectangle given to `path(in:)`. The mirroring itself (D16) is drawing and cannot be seen without pixels.

### Content shape

- C1. `contentShape(Rectangle())`, with a `RoundedRectangle`, with a `Path` larger than the view, and with `eoFill: true`: the frame of the view, its neighbors, and the proposal its content gets. Expected: no change.
- C2. On a `Group` of two views in a stack: whether they stay separate children of the stack.
- C3. The snapshot with and without it.

### Updates

- U1. A change of state that alters the corner radius, the fill color, the line width, the rectangle of a `Path`, or the inset: `body` counts of the owner and of a child, frames and snapshot after each step.
- U2. A child view that stores a shape as its input, when its owner is evaluated with an equal shape and with another one: whether the child's `body` runs. For `Rectangle`, `RoundedRectangle`, and a `Path`, which is
  `Equatable` but may be compared otherwise.
- U3. A child inside a content shape whose shape changes: whether the child is evaluated, and whether its state is kept.
- U4. A change of the frame around a shape: the rectangles its `path(in:)` gets, and no evaluation of `body` beyond the owner's.

### Values of the styles

- T1. The six properties of `StrokeStyle()` (D20) and of one with all arguments, and after each was set. `==` when one of them differs.
- T2. The two properties of `FillStyle()` (D21), after each was set, and `==`.

## Probe coverage

The public set records rectangle construction, degenerate rectangles, transforms,
rounded-corner coordinate tables and limits, empty and composed paths, value
semantics, string round trips and malformed strings, shape paths and insets,
style defaults and mutations, and style equality. Mounted probes record frames,
body counts and hosting snapshots for fixed and unbounded proposals, stacks,
layers, hidden shapes, custom shapes, content shapes and state changes.
The holdout set samples rectangle construction, circular and continuous rounded
corners, inset paths, absolute paths, path composition and style values, along
with mounted fill, stroke, inset fill, custom shapes, content shapes, and
updates to the shape or its frame. These are also observed by the public set.

The oracle has yet to establish the recorded values.

## Not probed: hit testing

No probe can deliver a touch in the oracle's host app ([TouchEvents](../UIKit/TouchEvents.md), [Controls](Controls.md)). A probe of the modifier sees the layout only. What would settle the rest is a real tap from outside of the process, by XCUITest, with a counter on
screen, at:

- a point inside the frame and outside of the content shape (the corner of a rounded rectangle with a large radius);
- a point inside a content shape that reaches beyond the frame;
- the inner part of two nested rectangles, with `eoFill` false and true;
- the empty part of a stack, with and without `contentShape(Rectangle())`.

On the target, a tap inside the view's content shape counts and one outside of it does not (D22). Where the page is silent, as for a shape that reaches beyond the frame, the target makes a choice, which the gaps file names.

## Not probed: drawing

Which pixels a fill, a stroke, a dash, a cap or a join covers, the default color, antialiasing and mirroring. Samples inside, on and outside of the edge of each would settle it; the item leaves them out.
