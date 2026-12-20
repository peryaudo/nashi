<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/FormControls

The behavior this area covers is in [the memo](../../spec/SwiftUI/FormControls.md). The following is not covered. Unless marked "declared", the name has no
declaration on the target. "Declared" here means that it traps when used. Pages read 2026-12-20: those in the memo's table, under
https://developer.apple.com/documentation/swiftui and https://developer.apple.com/documentation/uikit.

## Not verified against the oracle

No probe can deliver a touch in the oracle's host app ([TouchEvents](../UIKit/TouchEvents.md)). These are built after the documentation and shown only by unit tests on the target:

- a tap on the switch of a `Toggle`, the value it writes, and whether a tap on the label counts;
- a drag of the thumb of a `Slider`: the values written, their relation to the distance, the calls of `onEditingChanged`, and a touch beside the thumb;
- a tap on a segment of a `Picker`, the tag it writes, and a tap on the segment that is selected;
- the look of a control while it is touched, and its movement to a new value.

The memo's section "Not probed: changes by a touch" says what is documented of these and what is a choice.

## Left out by the item's goal

- Toggle styles: `toggleStyle(_:)`, `ToggleStyle`, `.switch`, `.button`, `.automatic` and their types, and custom styles.
- Picker styles other than the segmented one: `.automatic`, `.menu`, `.inline`, `.wheel`, `.navigationLink`, `.palette`, `.tabs` with their types. A picker without a style uses the
  automatic one and is therefore not covered either.
- The steps of a slider: the rounding to a step, under a drag and for a value between two steps. The initializer with a step is the one the first app calls, so its frame and its value on a step are covered.
- The labels of a slider: all initializers with `label:`, `minimumValueLabel:`, `maximumValueLabel:` or `currentValueLabel:`; ticks, `neutralValue:` and `enabledBounds:`.
- The pixels of the controls: colors, shapes and shadows, the thickness of a track, the font of a segment, `tint(_:)`.

## Not named by the goal

- `Toggle` with a title, an image or a symbol, for a collection of bindings (`sources:`), from a style's configuration, or for an app intent.
- `Picker` with a label view (`selection:content:label:`), with an image or a symbol, for a collection (`sources:`), or with `currentValueLabel:`.
- `labelsHidden()`, `controlSize(_:)`, `View.disabled(_:)` (declared), and the place of these controls in a `Form`, a `List`, a menu or a toolbar.
- `tag` read by another container, such as `TabView` or the selection of a `List`.
- Accessibility: the label, value and traits of each control, and the change by VoiceOver.
- `UIControl`, `UISwitch`, `UISlider`, `UISegmentedControl`: the memo's members read what SwiftUI shows. Coder initialization and standalone segmented-control title and count access are declared and trap. Target and action, tracking, state,
  `setOn(_:animated:)`, `setValue(_:animated:)`, the methods that insert segments, and everything for the appearance have no declaration.

The entries of the types that are not transcribed whole are under `SwiftUI/<Type>` and `UIKit/<Type>`, which are not target areas, with `membersTranscribed` false. What is missing stays so until these areas are queued.

## Beyond the bound of the item

These get at most the probes that the first review round holds, and those may fail on the target with their goldens unchanged. None is recorded yet.

- Feedback that does not come to rest: a control whose value or label follows its own measured size.
- Degenerate input: a range with equal bounds, a range or a value that is not finite, a step of zero or larger than the range, a picker without options.

## Open against the oracle

The public probes have oracle goldens. The touch test is `testHostedFormControlBindingsByTouch` in UIKitModuleTests. The test passed in `make test`. Its results are target-only. The target-only `testSegmentedPickerStyleReachesDeferredGeometryContent` also passed in `make test`, exercising a segment tap and verifying that the binding and selected index update in a deferred geometry reader.

After the oracle reruns with repaired `Color.blue` and `Color.green` setup, the area judge reported 58 of 65 passing. All public probes compile. The following seven probes remain open:

- `composition_tree`, `composition_live_tree`: the oracle comparator records three UIView descendants for each switch and slider and a null switch tint, whereas the target draws controls with layers, has no UIKit control descendants, and inherits the default tint. The target represents the segmented control with a private subclass of UISegmentedControl, with documented accessors overridden for the hosted options. The current snapshot comparator expects UISwitch, UISlider, UISegmentedControl and UIImageView nodes, and reports UISwitch, UISlider and UIImageView on the target. The private subclass is omitted from the comparator’s public-class list. In `composition_tree`, the oracle indicator root frame starts at y = 501.333333, and the target starts at 502.166667. Public control values and composed layout are independently exercised.
- `picker_ideal_size`: oracle width 186 points, target width 183 points. `picker_ideal_two_long`, `picker_ideal_two_mixed`: oracle width 124 points, target width 122 points. `picker_ideal_five_long`, `picker_ideal_five_mixed`: oracle width 310 points, target width 305 points. The equal-width short-title cases pass with 32 points per segment. The target's font and the unresolved metric rule leave a one-point-per-segment difference on the longer-title cases.
