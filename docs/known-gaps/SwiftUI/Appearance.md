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

- `overlay(alignment:content:)` and `overlay(_:in:fillStyle:)`. The style overlay supports a color through the existing style layout; pixels at safe-area edges are outside the frame observations.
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

## The dark style

The colors observed are in the [memo](../../spec/SwiftUI/Appearance.md#dark-style-of-the-systems-parts-m10). The ones below are not
verified against the oracle (ADR-0301); each is a UIKit dynamic color resolved dark unless a value is given.

| Part | Dark color on the target |
|---|---|
| Search field and its close button | the bar button's fill and rim |
| Magnifier, close mark | white |
| Search prompt and query | `secondaryLabel`, `label` |
| Segmented `Picker` track, selected segment, titles | `tertiarySystemFill`, `systemGray2`, `label` in the system font at 13 points |
| `ProgressView` | `secondaryLabel` |
| Back mark of UIKit's own `UINavigationBar` | its tint |

A `Divider`'s color is observed over black only; the target draws it translucent, as UIKit's `separator` is. The light style draws
neither the thumbs of `Toggle` and `Slider` nor anything of a segmented `Picker` ([FormControls](FormControls.md)). A color scheme set
in the environment alone does not reach the parts UIKit's traits color: the bar's titles, the back button and the search field. Views of
UIKit that SwiftUI does not host are outside this list.

Open, not verified against the oracle on the target: the back button under `tint(.red)` on a `NavigationStack`. The oracle recorded the
same circle and mark as without it ([memo](../../spec/SwiftUI/Appearance.md#dark-style-of-the-systems-parts-m10)), but
`View.tint(_:)` around a `NavigationStack` traps on the target, and a probe of its own would pass the item's bound of six.
`SystemFont/dark_back_button_points` now asks the untinted case only.

## Public judge

The revised public run reports 51/53 PASS. The style-overload compile and type checks pass, and the color substitutions resolve the earlier compilation failures. Two settled-animation comparisons still differ:

- `with_animation_appear`: the oracle records three front body evaluations and a front frame with x=189, width=40 (including reader size). The target records two evaluations, x=186.5 and width=45. Both show the root's animated change to step 2; the target also retains the leaf's width-increasing state write from `onAppear`.
- `with_animation_nested`: after the outer linear animation contains an inner `withAnimation(nil)` and three increments, the oracle records five front and four owner evaluations, with front x=186.5, y=428, height=26. The target records three front and two owner evaluations, x=190.5, y=427.5, height=27. The target coalesces the writes and applies the final value of all three increments. The oracle's recorded frame corresponds to the geometry for two increments. The probe does not record the underlying state value or explain why the final geometry differs.

These discrepancies remain open under the item's bound on probes of settled animations. The target preserves state writes and applies the final state immediately. The goldens do not establish a general rule for ordering or coalescing nested transactions or simultaneous appearance writes.
