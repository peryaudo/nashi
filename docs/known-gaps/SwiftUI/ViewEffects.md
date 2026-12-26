<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ViewEffects

The behavior this area covers is in [the memo](../../spec/SwiftUI/ViewEffects.md). The names below have no declaration on the target.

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
- `Angle.init(_:)` from `Angle2D`; the `Codable` and `Animatable` conformances of `Angle`. `UnitPoint` is declared with the gradients.
- `Color`, which the default shadow color and the examples of these pages use: it belongs to the area of `Color`, and this area declares none of it.

## Touch

The public probes of touch record `hitTest(_:with:)` on represented views, which the target cannot build (below). `Tests/ViewEffectTouchApp/recorded-trees.json`
records taps on gestures written outside these modifiers. The target agrees with it except for two taps.

- A tap 25 points beside a clipped frame, on content that overflows the frame: iOS delivers it, the target does not. The clip does not bound the gesture on either;
  the target's gestures cover the layout rect and not what overflows it, with a clip or without. It belongs to the gestures' own rule.
- A tap 15 points beside a view turned by 90 degrees (60 by 20, on the side it covered before the turn): iOS delivers it, the target does not. One 21 points beside
  a view scaled by a half is not delivered. No rule is established: a tolerance around a touch would explain it, and taps at graded distances from a plain view and
  from a turned one would settle it.

## Single pixels (PROMPT.md §7.6)

These probes stay failing with their goldens; the largest difference of a component is given.

- `clip_fill_style_antialiasing`: the slanted edge of a clip (0.26).
- `clipped_fractional_edges`: clip edges between pixels, which the simulator resamples from its screen scale (0.41).
- `order_scale_offset_rotation`: one edge of a rotated and scaled box (0.13).
- `shadow_of_composed_stack`: the corner pixel of a sharp shadow (0.20).
- `shadow_radius_four`, `shadow_radius_twelve`: one sample each of a blurred edge (0.012).

## Text width

`shadow_text_and_negative_offset` records `Shade` 48.33 points wide; the target's substitute for the system font gives 49.33, one point, with the frame's x half a
point aside. The substitute's widths are judged as system-font text is; nothing of this area enters them.

## Parts an effect cannot hold

- A part that puts itself in the hosting view (a navigation stack or a tab view) traps under an effect.
- A slider or a search field under a scale or a rotation traps; a `View.blur` around an effect that keeps a view of its own traps when drawn.
- A gesture written outside a scale or a rotation follows the drawn child only when no padding, frame or background stands between them; else it covers the layout
  rect. Outside `position` it follows the child through a padding or a frame, without a transform or content shape of the child's own.
- `zIndex` on a child of a `Group` of several views is lost under a padding or a frame written around the group.
- `contentShape` with kinds other than `interaction` shapes nothing: previews and pointer effects are not there, and the accessibility frame stays the view's.

## Beyond the bound of the item

Animated changes of these values other than a scale and its anchor ([Animations](Animations.md)); a view whose position or scale follows its own measured frame.

## Public probes waiting for names of other areas

These do not build on the target until the named type or member is declared (ScrollContainers, the accessibility modifiers, and no area yet for the last).

- `ScrollView` (ScrollContainers): `position_scroll_proposal`.
- The accessibility members of `NSObject`: `zindex_accessibility_order`.
- `UIViewRepresentable`, which the probes use to put a named `UIView` under a touch: `hit_clip_shape_corner`, `hit_clipped_overflow`,
  `hit_content_shape_accessibility_kind`, `hit_content_shape_even_odd`, `hit_content_shape_interaction_kind`, `hit_content_shape_preview_kinds`,
  `hit_content_shape_region`, `hit_content_shape_several_kinds`, `hit_content_shape_twice`, `hit_disabled_container`, `hit_disabled_front_sibling`,
  `hit_follows_zindex`, `hit_gesture_content_clipped`, `hit_gesture_content_disallowed`, `hit_shadow_region`, `hit_toggle_allows`,
  `hit_under_position_and_offset`, `hit_under_rotation`, `hit_under_scale`.
- Review finding open, not verified against the oracle: `conformance/probes/SwiftUI/ViewEffects/zindex_accessibility_order.swift`:70: `View.zIndex(_:)`: the order of the accessibility elements of overlapping children with different values in a stack (the target lists them in reading order, and those at one place in drawing order, back to front).
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewEngine.swift`:480: `View.scaleEffect(_:anchor:)` and `View.rotationEffect(_:anchor:)`: the accessibility frame of a text or control under a scale or a turn (the target gives the untransformed layout rect).
- Review finding open, not verified against the oracle: `docs/spec/SwiftUI/ViewEffects.md`:195: `View.contentShape(_:eoFill:)` written directly after `allowsHitTesting(false)`, with no padding between, inside a gesture: whether a tap on the view is received (the target delivers it).
