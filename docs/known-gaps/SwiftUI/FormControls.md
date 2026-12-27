<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/FormControls

The behavior this area covers is in [the memo](../../spec/SwiftUI/FormControls.md). The following is not covered. Unless marked "declared", the name has no
declaration on the target. "Declared" here means that it traps when used. Pages read 2026-12-20: those in the memo's table, under
https://developer.apple.com/documentation/swiftui and https://developer.apple.com/documentation/uikit.

## Not verified against the oracle

No probe can deliver a touch in the oracle's host app ([TouchEvents](../UIKit/TouchEvents.md)). These are built after the documentation and shown only by unit tests on the target:

- a tap on the switch of a `Toggle`, the value it writes, and whether a tap on the label counts;
- a drag of a `Slider` with a step, a touch beside the thumb or on it without a drag, and a drag of one inside a horizontal
  scroll view;
- a tap on a segment of a `Picker`, the tag it writes, and a tap on the segment that is selected;
- the look of a control while it is touched, and its movement to a new value.

The memo's section "Not probed: changes by a touch" says what is documented of these and what is a choice.

## Left out by the item's goal

- Toggle styles: `toggleStyle(_:)`, `ToggleStyle`, `.switch`, `.button`, `.automatic` and their types, and custom styles.
- Picker styles other than the segmented one: `.automatic`, `.menu`, `.inline`, `.wheel`, `.navigationLink`, `.palette`, `.tabs` with their types. A picker without a style uses the
  automatic one and is therefore not covered either.
- The steps of a slider: the rounding to a step, under a drag and for a value between two steps. The initializer with a step is the one the first app calls, so its frame and its value on a step are covered.
- The labels of a slider: all initializers with `label:`, `minimumValueLabel:`, `maximumValueLabel:` or `currentValueLabel:`; ticks, `neutralValue:` and `enabledBounds:`.
- The pixels of the controls: colors, shapes and shadows, the thickness of a track, the font of a segment; for `tint(_:)` see [Tint](Tint.md). The thumb of a
  `Toggle` and of a `Slider` and a segmented `Picker` are drawn in both styles. The
  dark drawing is in
  [Appearance](Appearance.md#the-dark-style).

## Not named by the goal

- `Toggle` with a title, an image or a symbol, for a collection of bindings (`sources:`), from a style's configuration, or for an app intent.
- `Picker` with a label view (`selection:content:label:`), with an image or a symbol, for a collection (`sources:`), or with `currentValueLabel:`.
- `labelsHidden()`, `View.disabled(_:)` (declared), and the place of these controls in a `Form`, a `List`, a menu or a toolbar.
- `tag` read by another container, such as `TabView` or the selection of a `List`.
- Accessibility: the label, value and traits of each control, and the change by VoiceOver.
- `UIControl`, `UISwitch`, `UISlider`, `UISegmentedControl`: the memo's members read what SwiftUI shows. Coder initialization is declared and traps. Segments exist only as a `Picker` gives them. Target and action (a `UISlider` that a finger drags changes `value` and sends nothing), tracking, state,
  `setOn(_:animated:)`, `setValue(_:animated:)`, the methods that insert segments, and everything for the appearance have no declaration.

The entries of the types that are not transcribed whole are under `SwiftUI/<Type>` and `UIKit/<Type>`, which are not target areas, with `membersTranscribed` false. What is missing stays so until these areas are queued.

## Beyond the bound of the item

These get at most the probes that the first review round holds, and those may fail on the target with their goldens unchanged. None is recorded yet.

- Feedback that does not come to rest: a control whose value or label follows its own measured size.
- Degenerate input: a range with equal bounds, a range or a value that is not finite, a step of zero or larger than the range, a picker without options.

## Open against the oracle

The public probes have oracle goldens. The touch test is `testHostedFormControlBindingsByTouch` in UIKitModuleTests. The test passed in `make test`. Its results are target-only. The target-only `testSegmentedPickerStyleReachesDeferredGeometryContent` also passed in `make test`, exercising a segment tap and verifying that the binding and selected index update in a deferred geometry reader.

After implementing the concrete segmented control and the public child views of the controls, the area judge reported 59 of 65 passing. The run including `toggle_initially_on_cycle` reports 60 of 66 passing. Both `toggle_initially_on_cycle` and `composition_live_tree` pass, including the state changes. The latest run adds six accessibility probes, all of which fail to compile, and reports 60 of 72 passing. The prior six failures remain open:

- `composition_tree`: the image of the indicator starts at y = 501.333333 on the oracle and at 502.166667 on the target. Since the indicator's views are placed on whole pixels, as the hosted controls are, the target gives 502.333333. The comparison now reaches that image after matching the three controls and their public children. The memo describes the unresolved rounding of the indicator's layout box. Control values and composed frames pass in probes of their own.
- `picker_ideal_size`: oracle width 186 points, target width 183 points. `picker_ideal_two_long`, `picker_ideal_two_mixed`: oracle width 124 points, target width 122 points. `picker_ideal_five_long`, `picker_ideal_five_mixed`: oracle width 310 points, target width 305 points. The equal-width short-title cases pass with 32 points per segment. The target's font and the unresolved metric rule leave a one-point-per-segment difference on the longer-title cases.
  The same five widths pass under `SwiftUI/SystemFont` with the limit for the system font; these five stay here unchanged.
- Open are the mark of a picker without a selection and the rounding of segment edges at other widths.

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
`accessibilityElements`. `tools/app-scenario clean-architecture-swiftui --steps 0` still reports the y coordinates of the three switches:
727, 838 and 874 on the target against 727.666667, 837.333333 and 873.333333. The cause: the app fixes the panel at `sizeCategory`
`.medium`, and the target's fonts do not follow `sizeCategory` ([EnvironmentTraits](../../spec/SwiftUI/EnvironmentTraits.md)), so its
rows are spaced for a 13-point footnote and not a 12-point one. The recorded control tops, 32.666667, 38.333333, 38.666667 and 36
points apart, are those of the spacing rule at 12 points. At the default size the probes `panel_rows_default_spacing_wide` and
`_overlay` of `SwiftUI/SystemFont` record the same vertical positions as the target's.

`opacity(_:)` fades the hosted controls and the progress indicator. The UIKit views of a `List`, a navigation container or a search
field below a faded container stay opaque.

No golden records `opacity(_:)` followed by `animation(_:)`: the oracle's runs of its probe did not agree.

The rule that a `VStack` or `HStack` keeps its proposal across the axis rests on that launch tree alone; no probe isolates it. See
[Layout](../../spec/SwiftUI/Layout.md#recorded-by-the-first-apps-launch-tree) and the overlay observations in
[FormControls](../../spec/SwiftUI/FormControls.md).

- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:2104: Default VStack spacing next to a ZStack (or an overlaid implicit group) of exactly one view that is a Text or a row containing text: the target uses the inner view's text distances, which no oracle answer confirms.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:3308: Segmented Picker titles and ideal width under environment(\.sizeCategory, _) other than large: the target keeps the large footnote.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/FormControls.swift`:258: The height of a List or Form row holding a Slider with other content above or below it (a VStack of a Text and a Slider), or in a row taller than one line of text, and the slider's place in it: the target counts the slider as 22 points high and draws its 31 about their middle.

## Control sizes

`controlSize(_:)` reaches the four controls ([memo](../../spec/SwiftUI/FormControls.md#control-sizes)). Public probes left failing, or not listed:

- `control_size_spinner`: its dark spoke samples. The samples turn with the time at which the oracle drew: the dark ones stand at a whole step of the fade,
  while the light ones and `SystemFont/dark_picker_progress_points` stand half a step into it, where the target's untinted spinner starts. The oracle
  records, sorted, 38, 59, 79, 99, 120 of 255 in the dark; the target gives 39, 49, 70, 90, 111. A recording that reads the indicator at a known moment of
  its turn could settle it.
- `control_size_spinner_indicator` names `UIActivityIndicatorView`, which the target does not declare. It does not build there and waits for that type from
  UIKit.
- No probe records a color of a single point of the tinted indicator (`control_size_spinner_red` asks only whether the drawing is red): the values turn
  with the indicator, so the shade of each spoke under a tint is not verified against the oracle.
- `control_size_picker_long_title`: the ideal width follows the advances of the system face, which the target does not have: 362 points on the oracle, 338 on
  the target at every size, as for the `picker_ideal_*` probes above. Which font a `large` picker's titles take is recorded by no probe; the target keeps
  the footnote.
- `control_size_spinner`, `_toggle`, `_slider` and `_picker` draw the whole screen several times and can take more than the 10 seconds a probe gets on a
  loaded machine. With a longer limit the last three pass.

## A dragged slider and the controls in a form's rows

Seen in `Tests/SwipeApp/recorded-trees.json`. These are no part of `harness/scenario-swipe`; the items named take them.

- The 140-point drags of `Tests/DragDistancesApp` (`middle-140`, `uislider-middle-140-left`): the simulator ends at 0.611
  and 0.397, the target at 0.582 and 0.418, 11.9 points of finger further on the simulator than the rule of the memo's
  "Dragging a slider" gives. A `UISlider` read 0.432 when the finger lifted and 0.397 by the next step, so the value goes
  on after the lift.
- Open, not verified against the oracle: those two steps again at 100 and 400 points a second, from the same start points
  and with the same rest of half a second before the lift, logging each touch's time and place, the value at each change,
  and the value at the lift and after settling. It could settle when the value goes on and how far. It was not made, for
  the reasons given under [UIScrollView](../UIKit/UIScrollView.md#how-far-a-drag-carries-the-content): a `swipe` step takes
  no speed, and the app's 24 steps are used.
- Smaller differences of up to a few points come from the last events of the simulator's synthesized drag (the memo of
  `UIScrollView`, D-drag5): 60 points in `Tests/SwipeApp` read 64% on the simulator and 65% on the target.
- `SwiftUI/ControlsInRows`: the simulator has the `UISlider` and its parts inside the row's cell; the target has them beside
  the list, and has none while the row is scrolled off. The form's indicator differs too: at (396, 808), 3 by 7, against
  y 802 at launch; after `back`, 3 by 270 at y 313.33 against 3 by 285.33 at y 285.33.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIControl.swift`:50: A UISlider inside a UIScrollView that takes the finger from it (touchesShouldCancel(in:) returning true, or a delayed touchesBegan): whether the slider's value still changes while the content scrolls (on the target it does).
