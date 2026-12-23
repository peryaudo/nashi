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

## Not named by the goal

- `Path`: building by `addLines(_:)`, `addCurve`, `addQuadCurve`, `addArc`, `addRelativeArc`, `addEllipse`, `addRects`, `addPath`, `closeSubpath()`; `addRoundedRect` with uneven corners
  (`RectangleCornerRadii`); `init(ellipseIn:)` and the forms of `init(roundedRect:...)`; `applying(_:)`, `offsetBy(dx:dy:)`, `strokedPath(_:)`; `normalized(eoFill:)` and the set operations.
- `Shape`: `sizeThatFits(_:)` as a requirement, with `ProposedViewSize`; `role`, `layoutDirectionBehavior`; `fill(style:)`, and `fill(_:style:)` of iOS 17.0; `stroke(_:lineWidth:)`, `stroke(lineWidth:)`, `stroke(style:)` and the forms
  with `antialiased`; `size`, `scale`, `rotation`, `offset`, `transform` and their types; the set operations. A shape of the app that implements one of the requirements compiles on the target, but its implementation is not called.
- `InsettableShape.strokeBorder` in its four forms.
- `Animatable.animatableData`, its associated type, `VectorArithmetic`, `AnimatablePair` and the `Animatable()` macro; `RoundedRectangle.animatableData`. Nothing of a shape is animated.
- The conformance of `Rectangle` and `RoundedRectangle` to `RoundedRectangularShape` (iOS 26.0).
- `View.contentShape(_:_:eoFill:)` with `ContentShapeKinds`; `clipShape`, `containerShape`.

The entries of `Path`, `Shape`, `InsettableShape`, `RoundedRectangle` and `Animatable` are under `SwiftUI/<Type>`, which are not target areas, with `membersTranscribed` false. What is missing stays so until these areas are queued.

## Drawing

- Only `Color` paints. Another `ShapeStyle` stops with a diagnostic, as does `Color.red`.
- `View.tint(_:)` colors only the unfilled shapes of a button's label. With a tint set, text in a button's label, `Toggle`, `Slider`, `Picker`, `ProgressView`, `NavigationLink`, the navigation bar of a `NavigationStack` or `NavigationView` and the field of `searchable` stop with a diagnostic. Without one, text in a button's label is drawn in the foreground color.
- A dynamic color sees the interface style of the environment's color scheme and no other trait of the hierarchy.
- `UIView.overrideUserInterfaceStyle` takes `unspecified` and `light`; `dark` stops with a diagnostic.
- A fill or stroke that is wider or taller than the window is drawn only where the window shows it at the time of layout.
- A negative line width stops with a diagnostic.
- What no probe asks is in the memo's section "Not probed: drawing".

## Not verified against the oracle

The region in which a tap counts under `contentShape(_:eoFill:)`. No probe can deliver a touch in the oracle's host app ([TouchEvents](../UIKit/TouchEvents.md)). The memo's section "Not probed: hit testing" lists the points that
would tell.

## Beyond the bound of the item

- Feedback that does not come to rest: a path or a corner radius that follows its own measured size.
- Non-finite and degenerate input: coordinates or corner sizes that are NaN or infinite, the null and the infinite rectangle, a transform without an inverse.

## Target hit region choices

The target intersects the shape with the gesture frame, uses local coordinates, and evaluates closed contours with the selected fill rule. Group modifiers apply to the individual laid-out members. The oracle has no touch observation for these choices.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:3129: Redraw of Shape.fill(_:style:) and Shape.stroke(_:style:) when an @Observable property read only inside the shape's path(in:) changes, with no view body reading it.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:4372: The color of an unfilled shape in the label of a NavigationLink, inside and outside a List, with and without a tint.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:2527: The color of an Image(uiImage:) with automatic rendering mode in a button's label, with and without View.tint(_:).
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:3437: The color of an unpainted shape with its own foregroundStyle in the label of an enabled Button.
