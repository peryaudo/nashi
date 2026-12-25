<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/ViewEffects

Spec memo for `clipped`, `clipShape`, `shadow`, `scaleEffect`, `rotationEffect`, `brightness`, `saturation`, `position`, `zIndex`, `allowsHitTesting` and
`contentShape` with its kinds, and for the types their signatures need. Evaluation is in [ViewCore](ViewCore.md), size and place in [Layout](Layout.md),
shapes, fill styles and `contentShape(_:eoFill:)` in [Shapes](Shapes.md), `offset`, `opacity` and overlays in [Appearance](Appearance.md), the delivery of a
touch in [TouchEvents](../UIKit/TouchEvents.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/ViewEffects.md).

The documented behavior is below; the answers of the oracle to the open items are under "Observed".

## Scope

What must match: global frames of the modified view and its neighbors, the front-to-back order, what a touch reaches, sample points of the drawing, and
`body` counts after each step, for views whose updates come to rest and for ordinary sizes. At most 80 public probes.

## Sources

Fetched 2026-12-23 in JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S is `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [clipped] [clipShape] | S/view/clipped(antialiased:), S/view/clipshape(_:style:) |
| [shadow] | S/view/shadow(color:radius:x:y:) |
| [scale] [scale.size] [scale.xy] | S/view/scaleeffect(_:anchor:)-pmi7, S/view/scaleeffect(_:anchor:)-7q7as, S/view/scaleeffect(x:y:anchor:) |
| [rotation] | S/view/rotationeffect(_:anchor:) |
| [brightness] [saturation] | S/view/brightness(_:), S/view/saturation(_:) |
| [position] [position.xy] | S/view/position(_:), S/view/position(x:y:) |
| [zIndex] [hit] | S/view/zindex(_:), S/view/allowshittesting(_:) |
| [content] [content.kind] | S/view/contentshape(_:eofill:), S/view/contentshape(_:_:eofill:) |
| [kinds] [interaction] [access] | S/contentshapekinds, its /interaction and /accessibility, and the pages of its other members |
| [UnitPoint] [Angle] | S/unitpoint, S/angle, and pages of their members |
| [white] [space] | S/color/init(_:white:opacity:), S/color/rgbcolorspace |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2). The later `scaleEffect` forms with `UnitPoint3D` are not declared.

## Documented behavior

### Clipping

- D1. A frame serves layout only: what reaches beyond it stays visible. `clipped` hides what extends beyond the view's layout bounds [clipped].
- D2. `antialiased` says whether the edges of the clipping rectangle are smoothed; it is false by default [clipped].
- D3. `clipShape` keeps the parts of the view that the shape covers and removes the rest; the shape itself is not drawn. The page says the shape fills the view's frame
  while keeping its aspect ratio. `style` tells how it is rasterized, `FillStyle()` by default [clipShape].

### Shadow

- D4. The shadow is drawn behind the view, offset by `x` and `y`, both 0 by default. A larger `radius` blurs more; radius 0 gives a sharp shadow [shadow].
- D5. The default color is white 0 at opacity 0.33 in the linear sRGB space [shadow].

### Scale and rotation

- D6. Scaling and rotating change what is drawn, not the view's dimensions or frame [scale] [rotation].
- D7. `scaleEffect` takes one factor for both axes, a `CGSize` of two factors, or `x` and `y`, each 1 by default. The anchor is `.center` by default
  [scale] [scale.size] [scale.xy].
- D8. `rotationEffect` turns the drawn content in the plane of the screen about the anchor, `.center` by default [rotation].

### Color

- D9. `brightness` takes a value described as going from 0, no effect, to 1, brightened fully to white [brightness].
- D10. `saturation` adjusts the intensity of colors. The page's example goes from gray at 0 to the full color at 1, and it speaks of increasing as well as decreasing [saturation].

### Position and order

- D11. `position` puts the view's center at the given point of the parent's coordinate space; `x` and `y` are 0 by default [position] [position.xy].
- D12. `zIndex` gives the order of overlapping views from back to front; the default is 0 and the larger value is in front [zIndex].

### Hit testing

- D13. `allowsHitTesting(false)` takes the view out of hit testing; `true` lets it take part [hit].
- D14. `contentShape(_:eoFill:)` sets the shape for hit testing, under the even-odd rule if asked [content].
- D15. `contentShape(_:_:eoFill:)` (iOS 15.0) sets a shape for the given kinds [content.kind]. `interaction` is the kind for hit testing and accessibility [interaction].
  `dragPreview`, `contextMenuPreview` and `hoverEffect` change their effect only, not hit testing; `accessibility` (iOS 17.0) changes the accessibility frame and path
  and sorting, not hit testing [access] [content.kind]. Several kinds can be applied to one view; `ContentShapeKinds` is an option set [kinds].
- D16. `focusEffect` is not listed for iOS and is not declared.

### Values

- D17. A `UnitPoint` holds fractions of a view's width and height, from the origin at the top, leading corner; values outside 0…1 lie outside the view. `zero` is the
  origin, `center` is 0.5 in both, and the named points correspond to the alignments of the same names. In right-to-left, the origin is at the top right [UnitPoint].
- D18. An `Angle` is read and made in radians or degrees; it is `Comparable` and `Hashable` [Angle].
- D19. `Color(_:white:opacity:)` makes a constant gray; the space is `.sRGB` and the opacity 1 by default [white] [space].

## Unspecified: confirm with a probe

Frames. Measure the modified view inside and outside of the modifier, with neighbors in a stack.

- U1. Whether each of `clipped`, `clipShape`, `shadow`, `brightness`, `saturation`, `allowsHitTesting`, `zIndex` and `contentShape` leaves every frame as it was.
- U2. Whether a global frame read by a `GeometryReader` inside `scaleEffect` or `rotationEffect` shows the transform (scaled, or the bounding box of the turned
  rectangle) or the untransformed place. Use an anchor other than the center and an angle of 30 degrees.
- U3. The size the result of `position` takes: all that is proposed, or the child's size. Also what the child is proposed, and the result in a stack beside a fixed view,
  at an unbounded proposal and in a `fixedSize` parent.
- U4. Whether the point of `position`, the `x` of `shadow`, a scale or rotation anchor and the turn sense of the angle are mirrored in right-to-left.

Drawing. Sample points; use distinct non-primary colors.

- U5. Where the clip of `clipped` falls for a view with a fractional frame, and what `antialiased` changes at an edge.
- U6. For `clipShape` with a shape whose path leaves its rectangle, or a `Circle` in an oblong frame: which pixels stay.
- U7. Whether `clipped` or `clipShape` cuts a child's shadow and an overlay written before it, and leaves those written after.
- U8. How `radius` maps to the blur: samples at several distances from a straight edge for radius 0, 4 and 12 (a Gaussian of standard deviation radius, radius/2, or another).
- U9. Whether the shadow is that of the whole composed view or of each child (two overlapping views in a `ZStack` with one `shadow`), whether a translucent view casts a
  weaker one, whether the holes of a text or stroke show it, and in which space the default color composes (the sample under a shadow of radius 0).
- U10. `brightness` of a mid color such as (100, 50, 200) at 0.2: adding the amount to each component gives another result than mixing with white, and either one differs
  in linear space. Also a negative amount, 1, and a view with transparency.
- U11. `saturation` at 0 of pure red, green and blue (the weights), at 0.5 and 2 of a mid color (space and clamping), and below 0.
- U12. Order of two effects: `brightness` then `saturation` against the reverse; `scaleEffect` before and after `offset` and `rotationEffect`; `clipped` before and after `scaleEffect`.
- U13. Whether a factor of 0 or below mirrors or hides, and whether text under a scale is drawn sharp or resampled.

Containers and chains.

- U24. Whether `brightness` and `saturation` on a container filter each drawn part or the composite: two overlapping translucent views in a `ZStack`, with amounts large
  enough to clamp, at the overlap and outside it.
- U25. Whether a color effect written after `shadow` changes the shadow, against the reverse order.

Order.

- U14. Whether `zIndex` acts only among the children of one `ZStack` or also in `VStack` and `HStack` with overlap, and whether it passes through `Group`, `ForEach`, a
  custom view's body or a padding around it (a value set within against one set outside).
- U15. The order among equal values (later child in front, or not), negative values, and of two `zIndex` on one view which wins. Also whether a change of
  `zIndex` keeps the child's state and evaluates its `body` again.
- U16. The order in the host's accessibility tree under `zIndex`.

Touch.

- U17. Whether `allowsHitTesting(false)` on a container disables descendants that say `true`, and whether the touch then reaches a sibling behind.
- U18. Whether a tap reaches a view at its drawn place or its layout place under `scaleEffect`, `rotationEffect`, `position` and `offset`.
- U19. Whether `clipped` and `clipShape` cut the touch region (a child larger than the clipped frame, a corner outside a circle), and whether `shadow` adds to it.
- U20. Which of two overlapping tappable views gets a tap after `zIndex` changes their order.
- U21. For a `contentShape` with several kinds or without `interaction`: that only `interaction` moves the touch region, and which of two content shapes on one view wins.
- U22. Whether `hitTest(_:with:)` of the hosting view tells apart the cases of U17 to U21 (nil against a view) without a delivered touch.

Updates.

- U23. The `body` counts when an effect's parameter changes, and when it is set to an equal value.

## Observed

Probe names are under `SwiftUI/ViewEffects/`.

- U1. None of the plain modifiers changes a frame (`frames_transforming_modifiers`, `clipped_order_with_offset`, `shadow_shows_stroke_holes`).
- U2. A global frame read inside a scale or a rotation is the bounding box of the transformed rectangle; the size the reader sees is the untransformed one
  (`geometry_inside_scale`, `geometry_inside_rotation`, `geometry_inside_flattened_scale`).
- U3. A positioned view takes what it is offered and, in a dimension left open, its child's size; the child is offered the same (`position_in_stack`,
  `position_fixed_size_parent`, `position_scroll_proposal`, `position_defaults`, `position_point_outside`).
- U4. In right to left the point of `position`, the anchor and the turn sense are mirrored (`rtl_position_point`, `rtl_rotation_and_anchor`);
  the offset of a shadow is not (`rtl_shadow_offset`).
- U5. The clip of `clipped` shows the same edges with and without `antialiased` (`clipped_fractional_edges`).
- U7. `clipped` and `clipShape` cut a shadow and an overlay written before them and leave those written after (`clip_cuts_shadow_and_overlay`).
- U8. The blur is a Gaussian of standard deviation `radius`, composed on encoded components (`shadow_radius_four`, `shadow_radius_twelve`, `shadow_radius_zero`).
- U9. Each drawn part casts its own shadow, onto the parts behind it too (`shadow_of_composed_stack`). A color's alpha weakens the shadow; `opacity` fades the view
  and its shadow as one (`shadow_translucent_view`). A stroke's hole shows in its shadow (`shadow_shows_stroke_holes`).
- U10. `brightness` adds the amount to each encoded component; alpha stays (`brightness_positive_mid_color`, `brightness_extremes`,
  `brightness_translucent_and_group`).
- U11. `saturation` mixes each color with its luma by the Rec. 709 weights on encoded components, past 1 too; a negative amount is 0 (`saturation_zero_primaries`,
  `saturation_half_and_double`, `saturation_negative`).
- U12. Adjacent `brightness` and `saturation` are clamped once, at the end (`order_brightness_and_saturation`); transforms and clips compose in the order written
  (`order_scale_offset_rotation`, `order_clipped_and_scale`).
- U13. A negative factor mirrors, 0 draws nothing (`scale_zero_and_negative`); enlarged text is resampled (`scale_text_sharpness`).
- U14, U15. `zIndex` orders the children of `ZStack`, `VStack` and `HStack`; it passes through a custom view, a padding, `Group` and `ForEach`; equal values keep
  the order of declaration, and of two on one view the inner holds (`zindex_in_zstack`, `zindex_in_linear_stacks`, `zindex_through_custom_view_and_padding`,
  `zindex_through_group_foreach`, `zindex_ties_and_negative`, `zindex_applied_twice`). A change keeps state (`zindex_change_keeps_state`). The extra `body`
  evaluations of its first step follow from the first comparison of a color made from a new `UIColor` object, which compares unequal ([ViewCore](ViewCore.md), V8).
- U17 to U21, for `hitTest(_:with:)` of the hosting view on a represented `UIView`: `allowsHitTesting(false)` takes out the whole subtree whatever is said within,
  and a sibling behind is reached; the view is reached where it is drawn under a scale, a rotation, `position` and `offset`; `clipped`, `clipShape` and `shadow`
  leave the region as it was; the front one by `zIndex` is reached (`hit_disabled_container`, `hit_disabled_front_sibling`, `hit_under_scale`,
  `hit_under_rotation`, `hit_under_position_and_offset`, `hit_clipped_overflow`, `hit_clip_shape_corner`, `hit_shadow_region`, `hit_follows_zindex`). The same
  probes tell nothing about the gestures of SwiftUI: the hosting view's `hitTest` does not show them.
- U24. Both filter each drawn part by itself. The filtered color is cut off below at 0 but not above 1: it is composited as it is and the result is clamped
  (`brightness_translucent_and_group`, `saturation_half_and_double`).
- U25. A color effect written after `shadow` changes the shadow's color too; one written before leaves it (`order_brightness_and_saturation`).

The target takes the recorded rules of `hitTest` for gestures too: a transform moves a region, a clip and a shadow leave it, the front sibling is met first, and a
gesture written after `position` meets the child where it is drawn, not the rest of the frame (`hit_under_position_and_offset`).

- U18, U19, for a gesture written outside the modifier, by taps delivered from outside the process (`Tests/ViewEffectTouchApp/recorded-trees.json`, one step a tap):
  - A clip does not bound the gesture: the corner outside a `Circle` clip and the overflow cut off by `clipped()` both receive the tap.
  - `allowsHitTesting(false)` followed by a padding or a frame leaves the gesture around it nothing: no tap on the view or beside it is received.
  - A `contentShape(Rectangle())` written around that padding, inside the gesture, gives the gesture the shape: a tap on the view and one in the padding are both
    received.
  - `position` inside a frame: the child receives the tap, the empty space 79 points away does not.
  - A scale bounds the gesture to what is drawn: a tap 21 points beside the scaled view, inside its layout rect, is not received.

## How to observe

- Frames by `GeometryReader` and a `PreferenceKey`; drawing by `drawHierarchy` into an sRGB bitmap of one pixel per point, as in [Shapes](Shapes.md#how-to-observe),
  with samples at least two points from painted edges except where the edge is what is asked.
- A probe of the oracle's host app cannot deliver a touch ([TouchEvents](../UIKit/TouchEvents.md)). U17 to U21 need a real tap from outside the process with a counter
  on screen, or whatever U22 shows the public `hitTest` to give.
- `UnitPoint`, `Angle` and `Color(white:)` serve here as arguments of the effects.

## Not probed

Animations of any of these values; a feedback of a measured frame into `position` or a scale. Non-finite arguments and a negative shadow radius trap on the target
with the modifier's name. Open: a tap 15 points beside a turned view, outside it and inside its unturned rect, is received.
Whether a touch has a tolerance around it is not known; taps at graded distances from a plain view would settle it.
A `contentShape` directly after `allowsHitTesting(false)`, with no padding between, inside a gesture, is taken to receive taps as the padded one does; a tap on
`view.allowsHitTesting(false).contentShape(Rectangle()).onTapGesture` would settle it.
