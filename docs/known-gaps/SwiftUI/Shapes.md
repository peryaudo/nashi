<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Shapes

The behavior this area covers is in [the memo](../../spec/SwiftUI/Shapes.md). The following is not covered. Unless marked "declared", the name has no declaration on the target.
"Declared" means that it traps when used. Pages read 2026-12-20: those in the memo's table, and the lists of members in https://developer.apple.com/documentation/swiftui/path and
https://developer.apple.com/documentation/swiftui/shape.

## Left out by the item's goal

`SwiftUI/ShapeKinds` has since declared `Circle`, `Ellipse`, `Capsule`, `UnevenRoundedRectangle`, `Path(ellipseIn:)` and further stroke and fill forms; see [its gaps](ShapeKinds.md).

`SwiftUI/PathBuilding` has since declared the building methods, `applying(_:)`, `offsetBy(dx:dy:)`, `strokedPath(_:)`, `trimmedPath(from:to:)` and `Shape.trim(from:to:)`
([memo](../../spec/SwiftUI/PathBuilding.md)).

- `Path.cgPath`, and `Path.init(_:)` for a `CGPath` (declared).
- The other shapes: `Circle`, `Ellipse`, `Capsule`, `UnevenRoundedRectangle`, `ConcentricRectangle`, `ContainerRelativeShape`, `ButtonBorderShape`, `AnyShape`, the glass and text input shapes, and the static
  members of `Shape` that make them (`.circle`, `.capsule`, `.rect` and its forms).
- A trim that is animated: the `animatableData` of the shape `trim(from:to:)` gives.

## Not named by the goal

- `Path`: `addRoundedRect` with uneven corners (`RectangleCornerRadii`); the `init(roundedRect:...)` forms other than `init(roundedRect:cornerSize:style:)`;
  `normalized(eoFill:)` and the set operations.
- `Shape`: `sizeThatFits(_:)` as a requirement, with `ProposedViewSize`; `role`, `layoutDirectionBehavior`; `fill(_:style:)` of iOS 17.0; `stroke(lineWidth:)` and the stroke forms
  with `antialiased`; `size`, `scale`, `rotation`, `offset`, `transform` and their types; the set operations. A shape of the app that implements one of the requirements compiles on the target, but its implementation is not called.
- `Animatable.animatableData`, its associated type, `VectorArithmetic`, `AnimatablePair` and the `Animatable()` macro; `RoundedRectangle.animatableData`. Nothing of a shape is animated.
- The conformance of `Rectangle` and `RoundedRectangle` to `RoundedRectangularShape` (iOS 26.0).
- `View.contentShape(_:_:eoFill:)` with `ContentShapeKinds`; `clipShape`, `containerShape`.

The entries of `Path`, `Shape`, `InsettableShape`, `RoundedRectangle` and `Animatable` are under `SwiftUI/<Type>`, which are not target areas, with `membersTranscribed` false. What is missing stays so until these areas are queued.

## Drawing

- Only `Color` and `Color.Resolved` paint. Another `ShapeStyle` stops with a diagnostic.
- What `View.tint(_:)` colors is in [Tint](Tint.md). It holds the colors of text in a button's label too.
- A dynamic color sees the interface style of the environment's color scheme and no other trait of the hierarchy.
- `UIView.overrideUserInterfaceStyle` takes `unspecified` and `light`; `dark` stops with a diagnostic.
- A fill or stroke that is wider or taller than the window is drawn only where the window shows it at the time of layout.
- A negative line width stops with a diagnostic.
- What no probe asks is in the memo's section "Not probed: drawing".

## Not verified against the oracle

The region in which a tap counts under `contentShape(_:eoFill:)`. No probe can deliver a touch in the oracle's host app ([TouchEvents](../UIKit/TouchEvents.md)). The memo's section "Not probed: hit testing" lists the points that
would tell.

## A probe near its time limit

`SwiftUI/Shapes/pixels_stroke_outlines` stays one probe. A review finding of `SwiftUI/CanvasWhenSeen` asked to split its stroked shapes into two or more probes: it takes about 6.5 s of its 10 s on a quiet
machine, with that item's drawing code as with main's, and timed out at a landing under load. It has a golden and is listed as passing, and the item's probe set is closed, so it is neither narrowed nor
replaced (PROMPT.md §7.6, "Bound of the review"). Open: its cost is that of the product's stroking, which the backlog line `SwiftUI/StrokedCornerCost` is to lower. Until then it can time out again on a
loaded machine. The recorded values are not in question.

## Beyond the bound of the item

- Feedback that does not come to rest: a path or a corner radius that follows its own measured size.
- Non-finite and degenerate input: coordinates or corner sizes that are NaN or infinite, the null and the infinite rectangle, a transform without an inverse.

## Target hit region choices

The target intersects the shape with the gesture frame, uses local coordinates, and evaluates closed contours with the selected fill rule. Group modifiers apply to the individual laid-out members. The oracle has no touch observation for these choices.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:3129: Redraw of Shape.fill(_:style:) and Shape.stroke(_:style:) when an @Observable property read only inside the shape's path(in:) changes, with no view body reading it.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:4372: The color of an unfilled shape in the label of a NavigationLink, inside and outside a List, with and without a tint.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:2527: The color of an Image(uiImage:) with automatic rendering mode in a button's label, with and without View.tint(_:).
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:3437: The color of an unpainted shape with its own foregroundStyle in the label of an enabled Button.
