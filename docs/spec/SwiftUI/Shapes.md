<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Shapes

Spec memo for `Path` built with `addRect` and `addRoundedRect` and read back, `Shape` with `path(in:)`, `fill` and `stroke` with a `StrokeStyle`, `Rectangle`,
`RoundedRectangle` and `contentShape(_:)`. Evaluation is in [ViewCore](ViewCore.md), the general rules of size and place in [Layout](Layout.md), and Core Graphics'
own paths in [CGPath](../CoreGraphics/CGPath.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/Shapes.md).

The oracle records for this area are summarized below.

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
Bounds and hit testing share Core Graphics’ internal path geometry through a Nashi-owned Swift ABI bridge. The bridge carries command tags and point arrays, with controls preceding the endpoint, and declares no public path geometry types.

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

- Added with entries for reading back: `Path.boundingRect`, `currentPoint`, `isEmpty`, `forEach(_:)`, the type `Path.Element` with its five cases; the six properties of
  `StrokeStyle`; the two of `FillStyle`; `RoundedRectangle.init(cornerSize:style:)`, `cornerSize` and `style`.
- `Path.init?(_:)` for a text was declared before as the witness of `LosslessStringConvertible`, without an entry. It has one now. It has no page of its own; the page is that of the requirement.
- The compile probes these entries name are in this area: `compile_path_members`, `compile_path_element`, `compile_stroke_style_members`, `compile_fill_style_members`,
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
- The `pixels_*` probes draw the hosting view with `drawHierarchy` into an sRGB bitmap of one pixel per point and record samples as `.sample`, at offsets from the top left of measured cells, each at least a point
  from every painted edge the probe expects, beside the frames and the host's tree. Paths made of lines are built by `Path(_:)` from a text (E12), since `move(to:)` and `addLine(to:)` are left out.
  No private view or layer is looked at beyond the snapshot.

## Oracle observations

- E1–E3: `rect_construction`, `rect_degenerate`, and `rect_transforms` record a move to (minX,minY), three lines through the standardized corners, then close. The direct and callback constructors compare equal. Degenerate rectangles retain their elements. Transforms map the points.
- E4–E5: `rounded_circular` records a move at the middle of the right edge, four lines and four cubics with quarter-circle handles. `continuous_small` records three cubics per corner, with the tangent extent approximately 1.528665 times the radius. `continuous_unequal` records independent scales on each axis. `continuous_wide`, `continuous_tall` and `continuous_square` record shortened tangent portions when they meet the middle of a side. `rounded_default` records equality with the continuous style.
- E6–E9: `empty_path` records null bounds, no current point and no elements for an empty path, but five elements for an added zero rectangle. `rect_construction` and `rounded_circular` record the start point after closing. `rounded_limits_circular` and `rounded_limits_continuous` record the degenerate rounded cases, including a different current point when the radius is zero. `rounded_transforms` records the bounds of the transformed rectangle rather than the tight bounds of its curves, contrary to D7. For the recorded nonuniform positive scale the elements correspond to scaling the radius before limiting each corner by half the shorter transformed side.
- E10–E11: `path_append_copy` records independent values after copying and appending. `path_equality` records inequality between the two corner styles and between a zero rounded rectangle and a rectangle. `path_description` records inequality after parsing even the integral rectangle's text.
- E12–E14: `path_description` records coordinates with six significant digits preceding the operation letters m, l, c and h. An empty path describes the null rectangle and cannot parse its own description. `path_parse_variants` records an empty string as an empty path, unknown letters and incomplete coordinates as nil and whitespace-separated valid operations as a path. `path_in_rect` records the unchanged absolute path and equality.
- S1–S5: `rectangle_path`, `rounded_rectangle_path`, `rounded_rectangle_mutation`, `rectangle_inset`, `rounded_inset_circular` and `rounded_inset_continuous` record the shape paths, mutable corner properties and cumulative insets. Insets reduce the radius and the rectangle; excessive insets return an empty path. For a negative-width rectangle, `rectangle_path` records standardized corner elements but the original origin for bounds and current point.
- S6–S7: `custom_shape_plain` records a zero-origin, pixel-rounded path rectangle, while its measured frame retains fractional dimensions. `proposal_custom` and `unbounded_custom` record the proposed size and an ideal dimension of ten when unbounded. The corresponding rectangle, rounded and path probes record the same layout behavior.
- V1–V9: `fill_fixed`, `stroke_fixed`, `fill_spacing_horizontal`, `fill_spacing_vertical`, `stroke_spacing_horizontal`, `stroke_spacing_vertical`, `path_view_sizes`, `custom_shape_fill`, `custom_shape_stroke`, `rounded_inset_fill`, `shape_stack_shares`, `shape_layers`, `shape_hidden` and `shape_right_to_left` record measured frames and host snapshots. Fill, stroke, and inset fill take the available layout size. The host has no child view for these shapes. The revised `shape_layers` uses the view-argument overlay and records all four measured frames at (156, 424.5), size 90 by 53.
- C1–C3: `content_shape_frames` records unchanged frames and no custom shape path calls. `content_shape_group` records separate group members: the two members and the neighboring view occupy widths 30, 40 and 20, with two 8-point gaps in the 106-point stack.
- U1–U4: `update_radius`, `update_fill`, `update_stroke`, `update_path`, `update_inset`, `update_rectangle`, `update_content_shape` and `update_custom_frame` record the counts and frames after state changes. In `update_path` an equal rectangle-backed path skips the child evaluation, whereas a different path evaluates it. In `update_stroke` and `update_fill` a directly painted rounded rectangle refreshes its child on the first update even with an equal style, and again when the width or color changes. In `update_inset` a filled inset rounded rectangle instead skips the child evaluation when its input is equal.
- T1–T2: `stroke_style_values`, `stroke_style_mutation`, `stroke_style_equality`, `fill_style_values`, `fill_style_mutation` and `fill_style_equality` record the documented defaults, field mutations and equality.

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
updates to the shape or its frame. It also samples pixels of fill rules and
insets, of caps, joins and dashes, and of dynamic colors, mirroring, a
background under opacity and a button label. These are also observed by the
public set.

The public goldens record the answers above.

## Review oracle observations

- E13: `path_parse_quadratic` accepts control-first quadratic coordinates and
  returns the tight curve bounds, with a height of 5 for the control at y=10.
  `path_parse_leading_line` accepts the line command but returns an empty
  path. `path_parse_move_after_close` retains the first closed subpath and
  the second move and line, with current point at the latter line's endpoint.
- E3: `rounded_combined_transforms` records the original corner geometry
  mapped by each of the two combined transforms, and bounds of the
  transformed rectangle. `rounded_reflection` records a standardized
  reflected rectangle with its initial move still at the middle of the right
  edge and the usual corner order.
- E11: `path_equality_parsed` records equality of separately parsed identical
  paths and inequality for different elements. `path_equality_translated`
  records equality of a directly constructed and a translated rectangle
  with matching final coordinates.
- U1–U2: `update_filled_rectangle` and `update_filled_custom` record child
  counts 1, 1, 2 across the initial, equal, and changed style inputs.
  `update_filled_path` and `update_stroked_inset` record 1, 2, 3.
  The custom shape records its local path rectangle at mount and on the
  changed style, and no new path rectangle on the equal-input update.

`Path.contains(_:eoFill:)` closes an open triangle that a move and a rectangle follow: a point
inside the triangle is inside and one left of it is outside, under both rules
(`path_contains_earlier_open`). `CGPath.contains` differs
([CGPath](../CoreGraphics/CGPath.md)).

`Path.move(to:)`, `Path.addLine(to:)` and `Path.contains(_:eoFill:)` are recorded in `api-docs`
under `SwiftUI/Path`, with `compile_path_containment_members`
([move](https://developer.apple.com/documentation/swiftui/path/move(to:)),
[addLine](https://developer.apple.com/documentation/swiftui/path/addline(to:)),
[contains](https://developer.apple.com/documentation/swiftui/path/contains(_:eofill:))). A move
starts a subpath, a line continues it, and `contains` answers under the nonzero rule, or the
even-odd rule with `eoFill`.

Not probed for these members: a point on an edge (Nashi answers as its hit testing does); two moves in
a row (Nashi keeps both); a line on an empty path and a move or line to a non-finite point (Nashi
traps). `forEach` after each, and `contains` at an edge's middle and at a corner, would settle them.

## Not probed: hit testing

No probe can deliver a touch in the oracle's host app ([TouchEvents](../UIKit/TouchEvents.md), [Controls](Controls.md)). A probe of the modifier sees the layout only. What would settle the rest is a real tap from outside of the process, by XCUITest, with a counter on
screen, at:

- a point inside the frame and outside of the content shape (the corner of a rounded rectangle with a large radius);
- a point inside a content shape that reaches beyond the frame;
- the inner part of two nested rectangles, with `eoFill` false and true;
- the empty part of a stack, with and without `contentShape(Rectangle())`.

On the target, a tap inside the view's content shape counts and one outside of it does not (D22). Where the page is silent, as for a shape that reaches beyond the frame, the target makes a choice, which the gaps file names.

## Drawing

The `pixels_*` probes record what the oracle draws:

- A fill covers the path by the nonzero rule, or the even-odd one (D21): `pixels_fill_rules`. Insets and both corner styles: `pixels_fill_insets`.
- A stroke is centered on the path and may reach beyond the frame (`pixels_stroke_outlines`), with the caps, joins, miter limit, dashes and dash phase of its style (`pixels_stroke_caps`, `pixels_stroke_joins`, `pixels_stroke_dashes`). The target strokes as Core Graphics does ([Stroke](../CoreGraphics/Stroke.md)).
- Without a fill or a stroke a shape takes the foreground color (D13): black in the light scheme, white in the dark one. A dynamic `UIColor` is resolved by the color scheme of the shape's environment (`pixels_color_schemes`).
- In the label of a button an unfilled shape takes the accent blue (0, 136, 255) in the light scheme; a fill keeps its color (`pixels_button_foreground`).
- In the label of a disabled button it takes the tertiary label color, (197, 197, 199) over white (SwiftUI/Gradients `button_label_foreground`).
- `tint(_:)` gives the unfilled shapes of a button's label that color in place of the accent, and leaves a shape outside of a button in the foreground color (`pixels_tinted_foreground`).
- In a right-to-left environment a path is mirrored within the width of the frame (D16, `pixels_right_to_left`).
- A change of the shape, color, fill rule, line width, dash phase or color scheme draws anew (`pixels_state_updates`), and the layers compose as other views do (`pixels_shape_layers`).

From the documentation alone: a fill is antialiased unless the style says otherwise (D21), and the path's coordinates start at the view's corner, rounded to the nearest pixel.

The oracle's drawing into one pixel per point changed samples about 1.5 points inside a painted edge by up to 5/255; the probes sample farther from the edges.

## Ended the process

The target stops with a diagnostic where it has to draw: a path with a coordinate that is not finite; a line width that is negative or not finite; a miter limit that is not finite; what `CGContext.setLineDash` traps on; a `ShapeStyle` other than `Color`; `Color.red`, which has no resolution yet, also as a tint. With a tint set, the target also stops at the drawing of text in a button's label and at a `Toggle`, `Slider`, `Picker`, `ProgressView`, `NavigationLink`, `NavigationStack`, `NavigationView` or `searchable`, whose tinted drawing is not there. A line width of zero and an empty path draw nothing.

## Not probed: drawing

A fill without antialiasing, a negative line width, and a fill or stroke that reaches far outside of the window. In a button's label: the dark scheme (the target takes `UIColor.systemBlue`), a disabled button in the dark scheme or with a foreground style of its own, the label of a button in a navigation bar, and `tint(nil)` within another tint (the target takes the accent). What else a tint colors is not probed.
