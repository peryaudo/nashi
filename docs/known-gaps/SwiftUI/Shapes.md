<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Shapes

The behavior this area covers is in [the memo](../../spec/SwiftUI/Shapes.md). The following is not covered. Unless marked "declared", the name has no declaration on the target.
"Declared" means that it traps when used. Pages read 2026-12-20: those in the memo's table, and the lists of members in https://developer.apple.com/documentation/swiftui/path and
https://developer.apple.com/documentation/swiftui/shape.

## Left out by the item's goal

- `Path.cgPath`, and `Path.init(_:)` for a `CGPath` (declared).
- The other shapes: `Circle`, `Ellipse`, `Capsule`, `UnevenRoundedRectangle`, `ConcentricRectangle`, `ContainerRelativeShape`, `ButtonBorderShape`, `AnyShape`, the glass and text input shapes, and the static
  members of `Shape` that make them (`.circle`, `.capsule`, `.rect` and its forms).
- Trimming: `Path.trimmedPath(from:to:)` and `Shape.trim(from:to:)`.
- The pixels that a fill or a stroke draws: which are covered, the foreground color as the default, the fill rule, dashes, caps, joins and miters, antialiasing, and the mirroring of a shape from right to left.

## Not named by the goal

- `Path`: building by `move(to:)`, `addLine(to:)`, `addLines(_:)`, `addCurve`, `addQuadCurve`, `addArc`, `addRelativeArc`, `addEllipse`, `addRects`, `addPath`, `closeSubpath()`; `addRoundedRect` with uneven corners
  (`RectangleCornerRadii`); `init(ellipseIn:)` and the forms of `init(roundedRect:...)`; `contains(_:eoFill:)`; `applying(_:)`, `offsetBy(dx:dy:)`, `strokedPath(_:)`; `normalized(eoFill:)` and the set operations.
- `Shape`: `sizeThatFits(_:)` as a requirement, with `ProposedViewSize`; `role`, `layoutDirectionBehavior`; `fill(style:)`, and `fill(_:style:)` of iOS 17.0; `stroke(_:lineWidth:)`, `stroke(lineWidth:)`, `stroke(style:)` and the forms
  with `antialiased`; `size`, `scale`, `rotation`, `offset`, `transform` and their types; the set operations. A shape of the app that implements one of the requirements compiles on the target, but its implementation is not called.
- `InsettableShape.strokeBorder` in its four forms.
- `Animatable.animatableData`, its associated type, `VectorArithmetic`, `AnimatablePair` and the `Animatable()` macro; `RoundedRectangle.animatableData`. Nothing of a shape is animated.
- The conformance of `Rectangle` and `RoundedRectangle` to `RoundedRectangularShape` (iOS 26.0).
- `View.contentShape(_:_:eoFill:)` with `ContentShapeKinds`; `clipShape`, `containerShape`.

The entries of `Path`, `Shape`, `InsettableShape`, `RoundedRectangle` and `Animatable` are under `SwiftUI/<Type>`, which are not target areas, with `membersTranscribed` false. What is missing stays so until these areas are queued.

## Not verified against the oracle

The region in which a tap counts under `contentShape(_:eoFill:)`. No probe can deliver a touch in the oracle's host app ([TouchEvents](../UIKit/TouchEvents.md)). The memo's section "Not probed: hit testing" lists the points that
would tell.

## Beyond the bound of the item

- Feedback that does not come to rest: a path or a corner radius that follows its own measured size.
- Non-finite and degenerate input: coordinates or corner sizes that are NaN or infinite, the null and the infinite rectangle, a transform without an inverse, a negative line width.

## Target hit region choices

The target intersects the shape with the gesture frame, uses local coordinates, and evaluates closed contours with the selected fill rule. Group modifiers apply to the individual laid-out members. The oracle has no touch observation for these choices.

## Public probe setup limitations

The target does not declare `Color.blue`. These probes stop at compilation,
so their recorded oracle frames, snapshots and update counts cannot yet be
compared: `content_shape_group`, `custom_shape_stroke`,
`fill_spacing_horizontal`, `fill_spacing_vertical`, `path_view_sizes`,
`shape_hidden`, `shape_layers`, `stroke_spacing_horizontal`,
`stroke_spacing_vertical`, and `update_fill`. The probe setup can use the
declared `Color(UIColor.blue)` initializer since these probes do not measure
the color's pixels.
