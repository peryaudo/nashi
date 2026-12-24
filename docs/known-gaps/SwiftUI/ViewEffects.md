<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ViewEffects

The behavior this area covers is in [the memo](../../spec/SwiftUI/ViewEffects.md). The names below have no declaration on the target, unless marked "declared".
Declared means that it traps when used.

## Beside the goal

- Masks and containers: `mask(alignment:_:)`, `mask(_:)`, `containerShape(_:)`.
- Other color effects: `contrast(_:)`, `colorInvert()`, `colorMultiply(_:)`, `grayscale(_:)`, `hueRotation(_:)`, `luminanceToAlpha()`, `blendMode(_:)`,
  `compositingGroup()`, `drawingGroup(opaque:colorMode:)`, the shader effects, `visualEffect(_:)`.
- Other transforms: `rotation3DEffect` in its forms, `perspectiveRotationEffect`, `projectionEffect(_:)`, `transformEffect(_:)`, `GeometryEffect`,
  `transform3DEffect`, the three-dimensional forms of `scaleEffect` (`Size3D`, `UnitPoint3D`, `x:y:z:`), `offset(z:)`, `rotation3DLayout`.
- The form of `scaleEffect` that returns a `ModifiedContent` of a type SwiftUI keeps to itself; the form that returns `some View` stands for it.
- `scaledToFit()`, `scaledToFill()`, `imageScale(_:)`.
- The shape modifiers `rotation`, `scale`, `offset` and `transform` of `Shape`, and `ShapeStyle.shadow` with `ShadowStyle`.
- `ContentShapeKinds.focusEffect`, not listed for iOS; what `dragPreview`, `contextMenuPreview` and `hoverEffect` change (previews and pointer effects); `onHover`.
- `Angle.init(_:)` from `Angle2D`; the `Codable` and `Animatable` conformances of `Angle` and `UnitPoint`; the other uses of `UnitPoint`, gradients among them.
- `Color.black`, `Color.primary`, `Color.opacity(_:)` and the rest of `Color`, which the examples of these pages use and which belong to the area of `Color`.
  Declared for the default shadow color only: `Color.RGBColorSpace` and `Color.init(_:white:opacity:)`.

## Not verified against the oracle

The oracle has not run. No probe of the host app can deliver a touch, so what a touch reaches (U17 to U21 of the memo) may stay unverified.

## Beyond the bound of the item

Animated changes of these values; non-finite or negative radii and factors beyond U13; a view whose position or scale follows its own measured frame.
