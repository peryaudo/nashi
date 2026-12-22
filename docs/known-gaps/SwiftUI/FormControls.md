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
- `UIControl`, `UISwitch`, `UISlider`, `UISegmentedControl`: the memo's members read what SwiftUI shows. Coder initialization is declared and traps. Segments exist only as a `Picker` gives them. Target and action, tracking, state,
  `setOn(_:animated:)`, `setValue(_:animated:)`, the methods that insert segments, and everything for the appearance have no declaration.

The entries of the types that are not transcribed whole are under `SwiftUI/<Type>` and `UIKit/<Type>`, which are not target areas, with `membersTranscribed` false. What is missing stays so until these areas are queued.

## Beyond the bound of the item

These get at most the probes that the first review round holds, and those may fail on the target with their goldens unchanged. None is recorded yet.

- Feedback that does not come to rest: a control whose value or label follows its own measured size.
- Degenerate input: a range with equal bounds, a range or a value that is not finite, a step of zero or larger than the range, a picker without options.

## Open against the oracle

The public probes have oracle goldens. The touch test is `testHostedFormControlBindingsByTouch` in UIKitModuleTests. The test passed in `make test`. Its results are target-only. The target-only `testSegmentedPickerStyleReachesDeferredGeometryContent` also passed in `make test`, exercising a segment tap and verifying that the binding and selected index update in a deferred geometry reader.

After implementing the concrete segmented control and the public child views of the controls, the area judge reported 59 of 65 passing. The run including `toggle_initially_on_cycle` reports 60 of 66 passing. Both `toggle_initially_on_cycle` and `composition_live_tree` pass, including the state changes. The latest run adds six accessibility probes, all of which fail to compile, and reports 60 of 72 passing. The prior six failures remain open:

- `composition_tree`: the image of the indicator starts at y = 501.333333 on the oracle and at 502.166667 on the target. The comparison now reaches that image after matching the three controls and their public children. The memo describes the unresolved rounding of the indicator's layout box. Control values and composed frames pass in probes of their own.
- `picker_ideal_size`: oracle width 186 points, target width 183 points. `picker_ideal_two_long`, `picker_ideal_two_mixed`: oracle width 124 points, target width 122 points. `picker_ideal_five_long`, `picker_ideal_five_mixed`: oracle width 310 points, target width 305 points. The equal-width short-title cases pass with 32 points per segment. The target's font and the unresolved metric rule leave a one-point-per-segment difference on the longer-title cases.
  The same five widths pass under `SwiftUI/SystemFont` with the limit for the system font; these five stay here unchanged.
- Open are the mark of a picker without a selection, the slider's views at
  the ends of the range, and the rounding of segment edges at other widths.

The new `toggle_accessibility_off`, `toggle_accessibility_on`,
`toggle_accessibility_disabled_off`, `toggle_accessibility_disabled_on`,
`toggle_accessibility_text_label`, and `toggle_accessibility_custom_label`
probes require `UIAccessibilityTraits`, the public UIKit accessibility
properties and `UIControl.isEnabled`, which are absent from the target
inventory. Their oracle recordings report inactive accessibility elements,
zero frames and traits, and nil labels and values except for the explicitly
set custom label. The app scenario exposes active accessible switches;
the relationship between these contexts remains open. See
[SessionRequests](../../spec/NashiHost/SessionRequests.md).

The `UIKit/UISegmentedControl/compile_members` oracle golden records `compiles: true`. Running `make conform FILTER=UIKit/UISegmentedControl` separately reports a build error, `no such module 'UIKit'`; the area is deliberately outside `TARGET_AREAS.txt`. The in-area `compile_uikit_controls` passes on the target.

The six new public `toggle_accessibility_off`, `toggle_accessibility_on`,
`toggle_accessibility_disabled_off`, `toggle_accessibility_disabled_on`,
`toggle_accessibility_text_label`, and `toggle_accessibility_custom_label`
probes await UIKit's public accessibility API, including the
`UIAccessibilityTraits` type and the element flag, label, value, traits and
frame properties of UISwitch. They also read the public `UIControl.isEnabled`
property. The local judge of `toggle_accessibility_custom_label` printed
`build_error` for the absent members. These public probes are retained for
oracle recordings and target implementation.

After rebasing onto UIKit's accessibility properties and `isEnabled`,
the area judge reported 64/72 PASS. The disabled cases compiled but read
true instead of false for `isEnabled`. With the hosted switch's enabled
state following the inherited environment, the next judge reported
66/72 PASS. All six accessibility probes now pass. The six remaining
failures are `composition_tree`, `picker_ideal_size`, `picker_ideal_two_long`,
`picker_ideal_two_mixed`, `picker_ideal_five_long` and `picker_ideal_five_mixed`,
with the same measurements listed above.
The filtered `testHostedFormControlBindingsByTouch` unit test passed,
including the disabled switch's public state and absence of a binding write
on a target-side tap.

## Open first-screen overlay geometry

The controls of the first app's overlay panel have the recorded x coordinates, sizes, alpha, private containers, thumb, filled track and
`accessibilityElements`. `tools/app-scenario clean-architecture-swiftui --steps 0` still reports their y coordinates: the switches stand at
724, 838 and 874 on the target against 727.666667, 837.333333 and 873.333333 (the segmented control, at 760 against 760.333333, and the
slider, at 799 against 798.666667, are within a pixel). The cause is the default spacing of rows that contain text: the recording's
control tops are 32.666667, 38.333333, 38.666667 and 36 points apart, the target's 36, 39, 39 and 36. The target gives 8 points between a
toggle and a row and between rows, since no golden says what spacing a row takes from a text inside it or how a toggle's text label
takes part. Open, not verified against the oracle: the global frames of each row, label and control of a `VStack` (default spacing) of a
`Toggle` with a footnote-bold text label, an `HStack` of text, `Spacer(minLength: 8)` and segmented `Picker`, an `HStack` of text,
`Spacer` and `Slider`, and two more such toggles. The `control_overlay_*` probes of `SwiftUI/SystemFont` set the spacing to 8 and do not
reach this.

`opacity(_:)` fades the hosted controls and the progress indicator. The UIKit views of a `List`, a navigation container or a search
field below a faded container stay opaque.

The rule that a `VStack` or `HStack` keeps its proposal across the axis rests on that launch tree alone; no probe isolates it. See
[Layout](../../spec/SwiftUI/Layout.md#recorded-by-the-first-apps-launch-tree) and the overlay observations in
[FormControls](../../spec/SwiftUI/FormControls.md).
