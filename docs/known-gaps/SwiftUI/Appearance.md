<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Appearance

The behavior this area covers is in [the memo](../../spec/SwiftUI/Appearance.md). The following is not covered. Unless marked "declared", the name has no
declaration on the target. "Declared" here means that it traps when used. Pages read 2026-12-20: those in the memo's table, under
https://developer.apple.com/documentation/swiftui.

## Left out by the item's goal

- The timing of animations and every state between the old and the new one. The target gives the final state at once, whatever the curve, the duration and the delay of the animation; the oracle is compared at rest only.
  With it: calls of `body` per frame for a view that conforms to `Animatable`, calls of a `GeometryReader`'s closure and of `onPreferenceChange` during an animation, the moment of `onDisappear` after an animated
  removal, and what a second change does to a running animation.
- Opacity applies to the existing drawn layers individually; compositing overlapping translucent layers as a single group is not covered by a pixel observation.
- The pixels of a blur. Drawing a visible blur of nonzero radius traps on the target; see [Controls](Controls.md).
- The mirroring that `flipsForRightToLeftLayoutDirection(true)` asks for where the direction is right to left: the pixels, and the fractional global frame changes inside the mirrored view (L3 of the memo). `flips_right_to_left` records the inner front and child origins shifted by 1/6 point with flipping on, whereas the target retains the original origins.

## Not verified against the oracle

No probe can deliver a touch in the oracle's host app ([TouchEvents](../UIKit/TouchEvents.md)). Unverified are therefore: that a button or a tap gesture under `disabled(true)` runs no action, the region in which an
offset view takes a tap, and whether a view at opacity 0 or below an overlay takes one. The memo's section "Not probed" says what is documented of these.

## Not named by the goal

- `overlay(alignment:content:)`, `overlay(_:ignoresSafeAreaEdges:)` and `overlay(_:in:fillStyle:)`. The oracle records distinct result types in `overlay_overload` for the implicit and explicit alignment forms. The target currently declares only the view overload, so the types agree and safe-area style drawing is absent. The new `compile_View_overlay_style` probe awaits the style overload in the owning View area.
- `background(ignoresSafeAreaEdges:)` without a style, `background(_:in:fillStyle:)`, `containerShape(_:)`, and styles other than a color, such as `Material` and the hierarchical ones.
- `animation(_:value:)`, `animation(_:body:)`, and `animation(_:)` for a view that conforms to `Equatable`, which is from iOS 15.0 and not deprecated. On the target such a view takes the deprecated form.
- `Binding.animation(_:)`, `ViewModifier.animation(_:)`, `transition(_:)`, `contentTransition(_:)`, `matchedGeometryEffect`, `geometryGroup()`.
- `withAnimation(_:completionCriteria:_:completion:)`, `withTransaction`, `transaction(_:)`, and every member of `Transaction`, whose type is declared without members.
- The other animations: `easeIn`, `easeOut`, `easeInOut` without a duration, the springs, `timingCurve`, `repeatCount`, `repeatForever`, `speed`, `CustomAnimation`; the requirements of `Animatable`.
- `Animation.description`, `debugDescription` and `customMirror` (declared): no rule gives their text, and nothing of it is recorded.

The entries of `View`, `EnvironmentValues`, `Animation` and `Transaction` are under areas that are not targets, with `membersTranscribed` false. What is missing stays so until these areas are queued.

## Beyond the bound of the item

These get at most the probes that the first review round holds, and those may fail on the target with their goldens unchanged. These inputs have no public observation.

- Feedback that does not come to rest: an offset or an overlay that follows its own measured frame, and `repeatForever`.
- Non-finite and degenerate input: an opacity below 0, above 1 or NaN; an offset, a delay or a duration that is negative, infinite or NaN.

## Public judge

The color calls and the metatype comparison below have since been repaired. A fresh oracle and target run are pending.

The public run reported 23/52 PASS. The following probes could not compile because the target lacks `Color.blue` and/or `Color.green`; the oracle records their mounted views and events, while the target gives a build error. The probe author can substitute `Color(UIColor.blue)` and `Color(UIColor.green)`. `overlay_overload` instead reports a compiler diagnostic for its type-comparison expression.

- `animation_delayed_update`
- `animation_linear_update`
- `animation_nil_update`
- `animation_plain_update`
- `background_safe_area_edges`
- `background_style_update`
- `blur_update`
- `disabled_controls`
- `disabled_update`
- `offset_update`
- `opacity_update`
- `opacity_zero_input`
- `overlay_flexible`
- `overlay_group_base`
- `overlay_large_alignments`
- `overlay_optional`
- `overlay_overload`
- `overlay_padding_order`
- `overlay_preference_order`
- `overlay_small_alignments`
- `overlay_update`
- `with_animation_appear`
- `with_animation_consecutive`
- `with_animation_delayed`
- `with_animation_insert`
- `with_animation_linear`
- `with_animation_nested`
- `with_animation_nil`
- `with_animation_throw`
