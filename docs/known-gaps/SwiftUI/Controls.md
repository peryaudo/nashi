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

## Tiled images without cap insets (open, not verified against the oracle)

`Image(uiImage:).resizable(resizingMode: .tile)` with zero cap insets: the target stretches the image over its frame instead of
repeating it. The documentation says that this mode repeats the image to fill the space
(https://developer.apple.com/documentation/swiftui/image/resizingmode/tile, the memo's D15 source). No golden records pixels:
`image_resizing_insets` and `image_tiled_ideal` record sizes and structure only. What could settle it is a probe that draws a
40 by 40 point image of four colors, tiled, in a frame of 160 by 120 points and records color samples at the middle of a
quarter of the first copy, at the same place one image width and one image height further on, and near the far corner:
repetition gives the first copy's color again, stretching gives the color of the frame's corresponding quarter. The probe set
of `SwiftUI/UnchangedPictureCost`, during which this was seen, is closed and its goal counts no added probe, so none is
recorded. That item keeps the picture as it was before.

## Left out by the item's goal

- Button styles: `buttonStyle(_:)`, `ButtonStyle`, `PrimitiveButtonStyle`, the built-in styles, `buttonBorderShape`, `controlSize`.
- Button roles: `ButtonRole`, `Button.init(role:action:label:)`, `init(role:action:)` and the other forms with a role.
- Determinate progress: `ProgressView.init(value:total:)` and its forms with labels, those for a `timerInterval`, and for a `Progress`.
- Symbol images: symbol rendering and variants (`docs/known-gaps/SwiftUI/Image.md`).
- Asset images: `Image(_:variableValue:bundle:)`, `Image(_:)` for an `ImageResource`, and the `label:` and `decorative:` forms. `Image(_:bundle:)` is in [AssetImages](AssetImages.md).

## Not named by the goal

- `Button` with a title, with an image or a symbol, from a style's configuration, or for an app intent.
- `ProgressView` with a label; `LinearProgressViewStyle`, `DefaultProgressViewStyle`, `.linear` and `.automatic`.
- Custom progress view styles: `ProgressViewStyle.makeBody(configuration:)`, `Body`, `Configuration`. A type of the app can conform to `ProgressViewStyle` on the target, since the protocol has no requirements there.
- `CircularProgressViewStyle.init(tint:)` (declared). `View.tint(_:)` is in [Tint](Tint.md).
- `Image` from a `CGImage` or from drawing instructions; `antialiased`, `allowedDynamicRange`, and the symbol and widget modifiers with their types; `Transferable`.
- `TapGesture`, `gesture(_:including:)` and the other gestures; `onTapGesture(count:coordinateSpace:perform:)`. See [Shapes](Shapes.md) for the content shape hit-region gap.
- See [Appearance](Appearance.md) for `disabled(_:)` and `isEnabled`.
- `aspectRatio(_:contentMode:)` for a `CGSize`, `scaledToFit()`, `scaledToFill()`; see [Layout](Layout.md).

The entries of `Button`, `Image`, `ProgressView` and `ProgressViewStyle` are under `SwiftUI/<Type>`, which are not target areas, with `membersTranscribed` false. What is missing stays so until these areas are queued.

## Beyond the bound of the item

These get at most the probes that the first review round holds, and those may fail on the target with their goldens unchanged. None is recorded yet.

- Feedback that does not come to rest: an image or a blur radius that follows its own measured size.
- Non-finite and degenerate input: an empty `UIImage()`, a scale that is zero or not finite, insets larger than the image, a negative, NaN or infinite radius, a `count` of zero or below.

## Rendering outside the public measurements

I10 is deferred within the degenerate-input bound. B5 (Gaussian pixel rendering) is [ViewBlur](../../spec/SwiftUI/ViewBlur.md)'s. The circular indicator animation appearance is not measured.

## Public conformance

All 56 public Controls probes pass after the color setup was repaired and the oracle goldens regenerated. The target-only tap test remains outside oracle verification.
