<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Controls

The behavior this area covers is in [the memo](../../spec/SwiftUI/Controls.md). The following is not covered. Unless marked "declared", the name has no
declaration on the target. "Declared" here means that it traps when used. Pages read 2026-12-20: those in the memo's table, under
https://developer.apple.com/documentation/swiftui.

## Not verified against the oracle

No probe can deliver a touch in the oracle's host app ([TouchEvents](../UIKit/TouchEvents.md)). The target-only unit test `SwiftUIAppSceneTests.testHostedControlTapActions` passes and exercises the button action, single and double tap gestures, and a tap outside their frames. The following remains unverified against the oracle:

- the action of a `Button` under an injected tap: that it runs, how often, and at which moment of the touch;
- the action of `onTapGesture(count:perform:)` under injected taps, for one and for several;
- the region in which a tap counts, and which action runs where buttons and gestures are nested;
- the look of a button while it is pressed.

The memo's section "Not probed: actions under a tap" says what is documented of these and what is a choice.

## Left out by the item's goal

- Button styles: `buttonStyle(_:)`, `ButtonStyle`, `PrimitiveButtonStyle`, the built-in styles, `buttonBorderShape`, `controlSize`.
- Button roles: `ButtonRole`, `Button.init(role:action:label:)`, `init(role:action:)` and the other forms with a role.
- Determinate progress: `ProgressView.init(value:total:)` and its forms with labels, those for a `timerInterval`, and for a `Progress`.
- Symbol images: `Image(systemName:)` and its form with a variable value, with symbol rendering, scale, and variants.
- Asset images: `Image(_:bundle:)`, `Image(_:variableValue:bundle:)`, `Image(_:)` for an `ImageResource`, and the `label:` and `decorative:` forms.

## Not named by the goal

- `Button` with a title, with an image or a symbol, from a style's configuration, or for an app intent.
- `ProgressView` with a label; `LinearProgressViewStyle`, `DefaultProgressViewStyle`, `.linear` and `.automatic`.
- Custom progress view styles: `ProgressViewStyle.makeBody(configuration:)`, `Body`, `Configuration`. A type of the app can conform to `ProgressViewStyle` on the target, since the protocol has no requirements there.
- `CircularProgressViewStyle.init(tint:)` (declared) and `View.tint(_:)`.
- `Image` from a `CGImage` or from drawing instructions; `renderingMode`, `interpolation`, `antialiased`, `allowedDynamicRange`, and the symbol and widget modifiers with their types; `Transferable`.
- `TapGesture`, `gesture(_:including:)` and the other gestures; `onTapGesture(count:coordinateSpace:perform:)`; `contentShape(_:eoFill:)` (declared).
- `View.disabled(_:)` (declared) and the environment value `isEnabled`: a button on the target is always enabled.
- `aspectRatio(_:contentMode:)` for a `CGSize`, `scaledToFit()`, `scaledToFill()`; see [Layout](Layout.md).

The entries of `Button`, `Image`, `ProgressView` and `ProgressViewStyle` are under `SwiftUI/<Type>`, which are not target areas, with `membersTranscribed` false. What is missing stays so until these areas are queued.

## Beyond the bound of the item

These get at most the probes that the first review round holds, and those may fail on the target with their goldens unchanged. None is recorded yet.

- Feedback that does not come to rest: an image or a blur radius that follows its own measured size.
- Non-finite and degenerate input: an empty `UIImage()`, a scale that is zero or not finite, insets larger than the image, a negative, NaN or infinite radius, a `count` of zero or below.

## Rendering outside the public measurements

I10 is deferred within the degenerate-input bound. B5 (Gaussian pixel rendering) remains open outside this item’s size, frame and structure measurements. The target preserves the blur layout and currently renders the underlying content. The circular indicator animation appearance is not measured.

## Public probe setup awaiting repair

The public judge reports compile errors for uses of `Color.blue` and `Color.green`, which are not declared on the target or in `api-docs/SwiftUI.json`. The existing `Color(UIColor)` initializer can wrap the corresponding UIKit colors. The final public run reports 33/56 PASS and 23 FAIL. These probes record the requested frames, counts and structural snapshots on the oracle, while the target produces no records because compilation fails:

- `blur_group_children`, `blur_opaque_layout`, `blur_radius_layout`, `blur_small_radius`, `blur_zero`
- `button_empty_label`, `button_flexible_label`, `button_hstack_spacing`, `button_large_label`, `button_multiple_label_children`, `button_small_label`, `button_vstack_spacing`
- `image_plain_spacing`, `image_stack_shares`
- `progress_hstack_spacing`, `progress_idle_counts`, `progress_replacement`, `progress_vstack_spacing`
- `tap_double_view`, `tap_fixed_view`, `tap_flexible_view`, `tap_group_children`, `tap_stack`

The probes need their setup colors changed by the probe author and rerun on the oracle. No color declarations are added by this item.
