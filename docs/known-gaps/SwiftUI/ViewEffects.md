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
- `Color`, which the default shadow color and the examples of these pages use: it belongs to the area of `Color`, and this area declares none of it.

## Not verified against the oracle

The oracle has not run. No probe of the host app can deliver a touch, so what a touch reaches (U17 to U21 of the memo) may stay unverified.

## Beyond the bound of the item

Animated changes of these values; non-finite or negative radii and factors beyond U13; a view whose position or scale follows its own measured frame.

## Public probes waiting for names of other areas

These do not build on the target until the named type or member is declared (ShapeKinds, ScrollContainers, the accessibility modifiers, and no area yet for the last two).

- `Circle` (ShapeKinds): `clip_circle_oblong`, `frames_plain_modifiers`, `hit_clip_shape_corner`, `hit_content_shape_accessibility_kind`,
  `hit_content_shape_interaction_kind`, `hit_content_shape_preview_kinds`, `hit_content_shape_region`, `hit_content_shape_several_kinds`, `hit_content_shape_twice`.
- `ScrollView` (ScrollContainers): `position_scroll_proposal`.
- The accessibility members of `NSObject`: `zindex_accessibility_order`.
- `View.fixedSize()`: `position_fixed_size_parent`.
- `UIViewRepresentable`, which the probes use to put a named `UIView` under a touch: `hit_clip_shape_corner`, `hit_clipped_overflow`,
  `hit_content_shape_accessibility_kind`, `hit_content_shape_even_odd`, `hit_content_shape_interaction_kind`, `hit_content_shape_preview_kinds`,
  `hit_content_shape_region`, `hit_content_shape_several_kinds`, `hit_content_shape_twice`, `hit_disabled_container`, `hit_disabled_front_sibling`,
  `hit_follows_zindex`, `hit_gesture_content_clipped`, `hit_gesture_content_disallowed`, `hit_shadow_region`, `hit_toggle_allows`,
  `hit_under_position_and_offset`, `hit_under_rotation`, `hit_under_scale`.
