<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/FormControls

Spec memo for `Toggle` with a label, `Slider` over a range, `Picker` in the segmented style over tagged content, `Divider`, and the circular progress style
set on a container. Evaluation and bindings are in [ViewCore](ViewCore.md), size and place in [Layout](Layout.md), labels in [Text](Text.md), the progress
indicator in [Controls](Controls.md), and the delivery of a touch in [TouchEvents](../UIKit/TouchEvents.md). What is left out is in
[the gaps file](../../known-gaps/SwiftUI/FormControls.md).

The public oracle run is recorded in `conformance/goldens/SwiftUI/FormControls`. The measured answers used by the implementation follow.

## Scope

What must match is the global frame of each control and its neighbors, the structural snapshot, the value that a control shows for its binding, and the `body`
counts after each step. Views come to rest and have ordinary sizes. The set of probes closes after the second review round.

The area has two halves. A value that the program writes to the bound state is judged by probes. A change that a tap or a drag makes cannot be
delivered in the oracle's host app. It is built after the documentation and shown by unit tests on the target; the gaps file names it as not verified.

The first app's package calls `Toggle(isOn:label:)`, `Slider(value:in:step:)`, `Picker(_:selection:content:)` with
`.pickerStyle(SegmentedPickerStyle())`, `Divider()` and `.progressViewStyle(CircularProgressViewStyle())` ([first-app](../../first-app.md)). The slider's
initializer with a step therefore has to build and lay out like the one without. Only the rounding to steps is outside of what the probes judge.

## Sources

Fetched 2026-12-20, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`, K for `https://developer.apple.com/documentation/uikit`.

| Tag | Page |
|---|---|
| [Toggle] [T.init] | S/toggle, S/toggle/init(ison:label:) |
| [T.auto] [T.switch] | S/togglestyle/automatic, S/togglestyle/switch |
| [hidden] | S/view/labelshidden() |
| [Slider] [S.init] [S.step] | S/slider, S/slider/init(value:in:oneditingchanged:), S/slider/init(value:in:step:oneditingchanged:) |
| [Picker] [P.init] | S/picker, S/picker/init(_:selection:content:)-6lwfn |
| [PS] [P.seg] [Seg] [V.ps] | S/pickerstyle, S/pickerstyle/segmented, S/segmentedpickerstyle, S/view/pickerstyle(_:) |
| [tag] | S/view/tag(_:includeoptional:) |
| [Divider] | S/divider |
| [UIC] [USw] [USw.on] | K/uicontrol, K/uiswitch, K/uiswitch/ison |
| [USl] [USl.val] [USl.min] [USl.max] [USl.cont] | K/uislider, K/uislider/value, K/uislider/minimumvalue, K/uislider/maximumvalue, K/uislider/iscontinuous |
| [USg] [USg.sel] [USg.n] [USg.title] [USg.app] | K/uisegmentedcontrol, K/uisegmentedcontrol/selectedsegmentindex, K/uisegmentedcontrol/numberofsegments, K/uisegmentedcontrol/titleforsegment(at:), K/uisegmentedcontrol/apportionssegmentwidthsbycontent |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2): [T.init] writes `ContentBuilder` for `ViewBuilder`.

## Documented behavior

### Toggle

- D1. A toggle has a `Bool` binding, which says whether it is on, and a label, which may be any view [Toggle] [T.init].
- D2. On iOS the default style is the switch in most contexts. A toolbar and a menu have their own [T.auto].
- D3. The switch style puts the label first and the switch after it. On iOS both together take all the width they are offered: the label touches the leading
  edge and the switch the trailing edge [T.switch].
- D4. A label of two texts is read as a title and a subtitle [Toggle].
- D5. A tap on the switch changes the state [T.switch]. Whether a tap on the label does so is not said.
- D6. Without its label ([hidden]) a toggle is only as wide as its control. The modifier is not declared here.

No page gives the size of the switch, its vertical place beside the label, the least distance between the two, or a height.

### Slider

- D7. A slider has a thumb on a straight track; the ends of the track are the ends of the range [Slider].
- D8. The place of the thumb is the place of the value in the range, scaled to 0 through 1 [S.init] [S.step].
- D9. Moving the thumb writes to the binding as it moves [Slider].
- D10. `onEditingChanged` is called when editing begins and when it ends; on iOS it begins with the drag of the thumb [S.init] [Slider]. That the
  argument is true at the beginning and false at the end follows from the example in [Slider].
- D11. Without bounds the range is 0 through 1 [S.init].
- D12. With a step the positions are the lower bound and its increments by the step [Slider]; the default step is 1 [S.step].
- D13. The minimum is at the leading end. This is documented for `UISlider` [USl]; for `Slider` it is an expectation.

No page gives a height, a least width, or what is shown for a value outside of the range. `UISlider` limits such a value to the range [USl.val];
whether `Slider` then also writes the limited value back is not said.

### Picker

- D14. A picker has a binding to the selected value, a label, and views as options [Picker]. A string label becomes a `Text` [Picker].
- D15. An option stands for the value of its tag. The type of the tag has to be the type of the selection [Picker].
- D16. `tag(_:includeOptional:)` also sets the tag for the optional of the type, unless `includeOptional` is false. A selection of type `Flavor?` then finds a tag
  of type `Flavor` [tag].
- D17. `ForEach` gives each view the element's `id` as its tag, where no `tag` is written. It counts when the type of the `id` is that of the selection, or the
  selection is its optional [tag] [Picker]. A `tag` written on the view replaces it [Picker].
- D18. `pickerStyle(_:)` sets the style for all pickers in the view it is called on [V.ps] [PS].
- D19. The segmented style shows the options in a segmented control [Seg]. `.segmented` gives the same type as `SegmentedPickerStyle()` [P.seg]. It is
  meant for two to five options [P.seg].
- D20. Selecting an option writes its tag to the binding [Picker].

No page says whether the segmented style shows the label on iOS, how wide and high the control is, what is selected when no tag equals the selection, or what
happens to an option that is no text. For the UIKit control, segments have equal widths unless asked to follow their content [USg.app], and a tap on the
selected segment changes nothing [USg].

### Divider

- D21. A divider separates other content. In a stack it spans the minor axis of the stack: the width in a `VStack`, the height in an `HStack`. Outside of a stack it
  is horizontal [Divider].

No page gives its thickness or the distance to its neighbors.

### Circular progress style

D7 to D9 of [Controls](Controls.md) hold. That area recorded the size and place of the indicator, also under a style set on a container. Here the form the package
uses is mounted next to the other controls; nothing about it is open except C1 and C2.

## UIKit controls

`UIControl`, `UISwitch`, `UISlider` and `UISegmentedControl` are declared with the few members that tell what a control shows: `isOn` [USw.on]; `value`,
`minimumValue` and `maximumValue` [USl.val] [USl.min] [USl.max]; `selectedSegmentIndex`, `numberOfSegments` and `titleForSegment(at:)` [USg.sel] [USg.n]
[USg.title]. There are two reasons:

- A probe can ask the views below the hosting view, by `as?`, for the public class and read the value. It compares numbers and strings instead of pixels.
- The snapshot writes the name of a class only if `api-docs` lists it.

No page says that SwiftUI uses these classes. That is E1. If the oracle finds none of them, the value has to be read from the frames of the views below the hosting
view, which the snapshot holds under private classes too, and the gaps file says so.

`selectedSegmentIndex` is -1 when nothing is selected [USg.sel]. `UISlider` holds a `Float`; a probe that compares its value with a `Double` uses values exact in
both, such as 0.25. Creating these controls in app code, with target and action, is not part of the area.

`UISegmentedControl` is a subclass of `UIControl` [USg]. Of its members only the three above are declared; its page lists many more, which are in the gaps file.
Its initializers `init(frame:)` and `init(coder:)` come from `UIControl`. The view that a segmented `Picker` puts into the tree is an instance of
`UISegmentedControl` itself, as the snapshot names it, and not of a subclass: a subclass that is not public is recorded as private, and its node is then lost
from the comparison. So the three members answer on the class for the segments that the picker gave it. A member that the picker does not need keeps the body
`nashiUnimplemented`. `titleForSegment(at:)` takes an index above the last one as the last, and gives nil for a segment without a title [USg.title].

## Declarations

- Declared before: the types, `Toggle.init(isOn:label:)`, `Slider.init(value:in:step:onEditingChanged:)`, the two `Picker.init(_:selection:content:)`,
  `pickerStyle(_:)`, `SegmentedPickerStyle.init()`, `Divider.init()`.
- Added: `Slider.init(value:in:onEditingChanged:)`, without which a call with no step got a step of 1; `View.tag(_:includeOptional:)`; `PickerStyle.segmented`.
  They are covered by the compile probe `compile_form_control_members`, which calls each one with and without its default arguments.
- Added in UIKit: the members of the last section, covered by the compile probe `compile_uikit_controls`. The entries of `UISegmentedControl` name a compile probe
  of the area that owns the type, `UIKit/UISegmentedControl/compile_members`: the class as a `UIControl`, `selectedSegmentIndex` read and written as `Int`,
  `numberOfSegments` read as `Int`, `titleForSegment(at:)` as `String?`. It calls nothing at run time. `compile_uikit_controls` stays as it is.
- `PickerStyle` has no public requirement on its page, so an app cannot write a style.

### Which area the entries are under

`SwiftUI/FormControls` keeps the entries of `SegmentedPickerStyle`, which is whole. Types that are not transcribed whole go to areas that are not targets:
`SwiftUI/Picker`, `SwiftUI/PickerStyle`, `SwiftUI/Slider`, `SwiftUI/Toggle`, and `UIKit/UIControl`, `UIKit/UISwitch`, `UIKit/UISlider`, `UIKit/UISegmentedControl`.
The modifiers are under `SwiftUI/View`, `Divider` under `SwiftUI/Layout`, as before.

## How to observe

- Mount in a hosting controller in a window, as the probes of [Controls](Controls.md) do. Take frames by a `GeometryReader` in the background of the control, of
  its label and of its neighbors.
- A label of fixed size, such as a color in a frame, keeps the font out. For a text label of a toggle use the test font by `Font.custom(_:fixedSize:)`. The titles of
  segments are drawn by the control: whether a font reaches them is P7, so sizes that depend on them are read apart from the others.
- Put the snapshot in a probe of its own. A control is an accessibility element, whose value the snapshot records on the oracle and the target's probe host does not.
  A difference there must not hide the frames and the counts.
- Change state by a closure that the view hands out when it appears, then let the main run loop turn until nothing changes. A control may move to its new value over
  time: read the public value after that, and do not record the frames of the thumb in between.
- Record the calls of a `Binding(get:set:)` setter in each probe of values: whether mounting alone writes.
- Nothing public delivers a tap. Do not call `sendActions(for:)` or look for recognizers.

## Oracle observations

- E1, T2, S2, P1: `composition_tree` records a UISwitch of 63 by 28 points, a UISlider of 31 points in height, and a UISegmentedControl of 32 points in height within a 31-point layout. The tree contains UIKit children and private wrapper views; the section "The recorded view tree" gives it whole.
- E2, E5, T9: `toggle_state_changes` records no setter writes when mounted or changed by the program, constant control and label frames, and the new switch value. Its owner evaluates on a changed value but not an equal write. The label and sibling evaluate at the first change and are then reused.
- T1, T3–T5: `toggle_flexible_label` reserves 69 points from the offered width; `toggle_narrow_offer` records a 69-point minimum with a zero-width flexible label. `toggle_ideal_size` adds 69 points to the fixed label's ideal width. `toggle_tall_label` and `toggle_empty_label` show a height of at least 28 points, or the height of a taller label. `toggle_multiple_children` records two label views stacked vertically with 8 points between their edges.
- T8, S3, P3: `toggle_vertical_spacing`, `toggle_horizontal_spacing`, `picker_vertical_spacing`, `picker_horizontal_spacing`, `slider_range_values` record 8-point gaps to fixed color neighbors.
- S1, S4–S5, S8: `slider_small_offer` records the offered width and 31-point height, and `slider_ideal_size` records zero ideal width. `slider_range_values` records UISlider values normalized into 0 through 1 regardless of the bound range, and `slider_outside_range` records clamping without a setter write. `slider_step_layout` records the same frame and normalized value for the stepped and continuous slider even between steps.
- P1, P4–P6: `picker_small_offer` records a 90 by 31 point frame. `picker_duplicate_tags` records the first equal tag selected. `picker_optional_tag_disabled` records index -1 for both nil and a plain tag when optional promotion is disabled. `picker_implicit_ids` records selection by the ForEach id. `picker_option_content` records the three segment titles and only the custom option's body count, without an option frame.
- P9: `picker_style_scope` records two pickers under an enclosing segmented style, each 235 by 31 points. The inherited style applies to deferred descendants as specified by D18. The target carries the style in the environment and exercises a picker constructed by `GeometryReader` in `testSegmentedPickerStyleReachesDeferredGeometryContent`.
- V1, V3, V5, V7: `divider_root` records a horizontal divider one third point thick at scale 3, filling the offered width with an ideal width of 10 points. `divider_horizontal_spacing` and `divider_vertical_spacing` record 8-point gaps; `divider_tree` records no UIKit child.
- C1 and C2: `composition_progress_style` records a 20 by 20 point progress indicator and the same control sizes as the individual layout probes.

## The recorded view tree

From `composition_tree` (three options, the second selected) and the five phases of `composition_live_tree` (two options). Both are 236 points wide inside the padding
and at scale 3. The comparison leaves out a private view and puts its public children in its place, so only the public views below have to be there, in this order. All are
shown with alpha 1, not hidden, opacity equal to alpha, bounds at the origin, no background and corner radius 0 unless said. "Tint" is the recorded default tint
(0, 0.533333, 1, 1). Frames here are relative to the control, also where a private view stands between.

**Toggle.** `UISwitch` 63 by 28 in a private view 61 wide, at the trailing edge; its own `tintColor` reads nil, while the views below read a color.

| Below the switch | Frame | Other |
|---|---|---|
| `UIView` | 0, 0, 63, 28 | background (0.235294, 0.235294, 0.262745, 0.298039) in both states; radius 14; Tint |
| `UIView` | 0, 0, 63, 28 | radius 14; Tint; green background (0.203922, 0.780392, 0.34902, 1) when mounted on before any state change; holds the next two |
| - `UIImageView` | off: -567, 0, 630, 31; on: 0, 0, 630, 31 | hidden at mounting in either state; visible after the first state change in either direction and subsequent changes; Tint |
| - `UIView` | 0, 0, 63, 28 | Tint; holds two empty `UIImageView` of size 0 at (48, 14), alpha 1 off and 0 on, tint near 0.7 gray, and at (15, 14), alpha 0 off and 1 on, tint white |
| `UIView` | off: 2, 2, 37, 24; on: 24, 2, 37, 24 | tint of the track's gray when off, green when on; holds a white `UIView` of the same size with radius NaN |

**Slider.** `UISlider` of the offered width by 31; Tint everywhere. Let p be the normalized value and W the width.

| Below the slider | Frame | Other |
|---|---|---|
| `UIView` | 0, 21.5, W, 3 | |
| `UIView` | 0, 12.5, W, 6 | radius 3; holds the next two |
| - `UIView` | 0, 0, W, 6 | background (0, 0, 0, 0.1) |
| - `UIView` | 0, 0, 68.25 at p = 0.25 and 167.75 at 0.75, 6 | background Tint; radius 3 |
| `UIView` | 50 at p = 0.25 and 149 at 0.75, 4, 37, 24 | holds a white `UIView` of the same size with radius NaN |

The two widths are 18.5 + p (W - 37), the center of the thumb. The two places of the thumb are p (W - 37) to a whole point. The ends of the range and narrow sliders are recorded by
later probes, under "Faded containers and narrow controls".

**Picker.** `UISegmentedControl` of the offered width by 32 in a private view 31 high; radius 16; Tint everywhere.

| Below the segmented control | Frame | Other |
|---|---|---|
| `UIView` | 0, 0, W, 32 | radius NaN |
| one `UIImageView` for each option, in order | 0, 78 and 157 with the widths 78, 79, 79; for two options 0 and 118, each 118; height 32 | holds a `UIImageView` of width 0 and height 32 at its trailing edge, which holds another of the same size at 0, 0. The outer one has alpha 0 in the last segment and 1 in the others; the inner one has 1 |
| `UIView` | 0, 0, W, 32 | holds the next two |
| - `UIView` | 80, 2, 75, 28 for the second of three; 2, 2, 114, 28 and 120, 2, 114, 28 for the first and second of two | holds a white `UIView` of the same size with radius NaN |
| - `UIView` | 0, 0, W, 32 | its children are private: the titles |

The edges of the segments fit k W / n rounded down to a whole point; the recorded cases allow other rules. The selected segment's mark is its segment less 2 points on each side.
The titles are in private views, so their places, which follow the system font, are not compared. Without a selection the mark was not recorded in a tree.

**Progress.** One `UIImageView` of 20 by 20 with Tint in private views. In `composition_live_tree` it stands at the origin of its box. In `composition_tree` the box is
recorded as 19.666667 high from y = 502.333333 and the image one point above it, at 501.333333. There the unrounded edges of the box, computed from the recorded
sizes and the 8-point gaps, are 502.1666… and 522.1666…, each half way between two pixels: the upper one went up and the lower one down. The image then fits being centered in the
box and moved down to a whole point. One case does not establish that rule.

**Divider.** No view. `composition_live_tree` writes the state of the toggle, the slider, the picker and the toggle again; only the nodes named with two values above change.

A tree on the target is built by rules from the state, the sizes and the options of the control, the same in every view. The empty image views are part of it as they
are recorded. No page gives a meaning to a corner radius that is not a number; that a system view with capsule ends reports it is a reading of these two goldens. If the target cannot
give one of these values by such a rule, the probe stays failing and the gaps file says which value is missing. It is never set for a probe.

`control_overlay_visible_natural` and `control_overlay_hidden_natural`
also record a switch initially on, with the fill image at x=0 and hidden,
and the enclosing public view with the green background (0.203922, 0.780392, 0.34902, 1).
In `composition_live_tree` the image becomes visible after a change from off
to on and remains visible on return to off.

The public `toggle_initially_on_cycle` probe mounts a single toggle with its state true,
changes that state to false, then true in the same mounted view. Each settled
phase records the model and UISwitch values, binding writes, the frames of
all descendant UIImageViews relative to the switch, their hidden and alpha
values, their enclosing views' background colors, and the structural snapshot.

`toggle_initially_on_cycle` records the same UISwitch instance throughout the
initial on, changed off and changed on phases, with no binding writes from mounting
or programmatic changes. Initially the fill image is hidden at (0, 0, 630, 31),
with alpha 1 and an enclosing green background (0.203922, 0.780392, 0.34902, 1).
After changing to off the image is visible at (-567, 0, 630, 31), with no parent
background. Returning to on moves the image to (0, 0, 630, 31), and it remains
visible with no parent background. Alpha is 1 throughout. Together with
`composition_live_tree`, this establishes the resting presentation until the first
settled change in either direction. Retain the hosted switch with its mounted view
identity and remember whether its value has changed.

A value written in `onAppear`, before the switch is first shown, is not such a change. The step `flag` of
`apps/clean-architecture-swiftui/recorded-trees.json` shows it: a sheet's switch bound to state that starts false and is set to
true in an `onAppear` has the initial-on presentation (fill image hidden, green parent). The target counts no change made within
the render that first draws the switch.

The first-screen item’s public target judge reported 60/66 PASS, including
`toggle_initially_on_cycle` and `composition_live_tree`; the six previously
documented failures remained. The build completed with zero errors and warnings.
The first-screen replay exited 1 at the navigation title accessibility frame width,
expected 155.333333 points and actual 159.0 points.
The subsequent session snapshot review removed fields synthesized without
public accessibility state. The latest replay instead reports the missing
accessibility key on the same title node. See
[SessionRequests](../NashiHost/SessionRequests.md) for the new oracle evidence.

Other unspecified cases are the mark of a picker without a
selection (no view, a hidden one, or alpha 0); the segment edges for widths that tell rounding down from other rules, such as W = 235 with three options (78 and 156, or 157).

## Recorded by the first app's launch tree: a faded and narrow panel

`apps/clean-architecture-swiftui/recorded-trees.json`, step `launch`, holds the controls in a 44-point overlay at opacity 0. No probe
records these; the unit tests named below hold them on the target.

- Each control has alpha 1 and stands in a private view of its layout size (61 by 28 for the switch, 31 high for the others) with alpha 0.
  The private views above that have alpha 1. The target puts every hosted control in such a container and applies `opacity(_:)` to the
  container, nested opacities multiplying. `animation(_:)` after it changes nothing at rest.
  (`testOpacityFadesHostedControlsAndNarrowSliderKeepsItsThumb`, `test_session_tree_faded_hosted_controls`)
- A slider 10 points wide keeps the 37 by 24 thumb. With W = 10 and p = 3/11 the thumb is at x = -7 and the filled track is 11.136363
  wide: p (W - 37) to a whole point and 18.5 + p (W - 37), as at the recorded wider widths. The ends of the range are under
  "Narrow controls".
- A segmented control lists one element for each segment in `accessibilityElements`: the title as label, an empty value, traits `button`,
  with `selected` added on the selected one, and the segment's frame on the screen. The segments of a 10-point control are 3, 3 and 4
  wide. The session tree writes the list; the ProbeKit host on the target does not record it. The members are not declared.

## Rows that contain text

`SwiftUI/SystemFont/panel_rows_default_spacing_wide` and `_overlay` record the default spacing of a `VStack` of rows; the unit test
`testStackRowsTakeTheirDefaultSpacingFromTheirText` holds the same distances on the target, and the pairs
`default_spacing_pairs_footnote` and `_title` record them by twos.

- A text asks for a distance above and below it, as beside a color ([Text](Text.md), "Stack spacing beside a view that is
  not text"). Footnote: 4.802409 and 8.020671. Title: 10.420573 and 17.352214.
- An `HStack` passes on the distances of its text, at its own edges, however high the row is. Horizontal padding keeps them.
- An `HStack` of only texts and spacers counts as a text (`default_spacing_text_only_rows`): between it and another such row or a `Text`
  the gap is the lower one's leading rounded up to the pixel, 2.666667 for footnote and 0.666667 for title.
- Between two neighbors the gap is the larger of the distances they ask for, and 8 points when neither asks. So a toggle above a row is
  4.802409 from it, a row above anything is 8.020671, and a toggle, whose text label asks for nothing, is 8 from a toggle or a slider.

Not probed: two texts of different fonts in one row (the target takes the larger of each distance and of the leadings), a row with a
control beside a `Text` (the target takes the larger of the two distances), vertical padding around a text or row (the target drops the
distances), a `ZStack` of several views and a row made by a `VStack` (they ask for nothing). A `ZStack` of one view asks what that view asks,
which the app's launch tree shows for a row and no probe records. Settled by frames of a row with a footnote and a title text
above and below a color, a `Text` above and below a row with a slider, and a row padded at the top.

## Faded containers and narrow controls

`opacity_zero_container_controls` and `opacity_nested_halves_controls` record the private view above each control with alpha 0, and 0.25
for two nested halves, and the control with alpha 1. The probe that ended in
`animation(.default)` got no golden, since three oracle runs did not agree, and is discarded. That `animation(_:)` changes nothing at rest
rests on the launch tree, and the unit tests show it on the target.

`slider_narrower_than_thumb` (widths 0, 10, 18 and 30 at values 0, 0.5 and 1):

- The thumb keeps 37 by 24, at p (W - 37) to a whole point.
- The filled track is empty at p = 0 and W wide at p = 1. Between the ends it is 18.5 + p (W - 37), which the probe (p = 0.5) and the
  launch tree (p = 3/11, above) record.
- Without width the two track views have no corner radius, and the filled part is 6p high at the bottom of the track.

`picker_narrower_than_segments`: the mark of a selected segment is the segment less 2 points on each side where the segment is 4 points
wide or wider (the launch tree records 4), and the whole segment where it is 2 or 3.

`slider_wider_range_ends` (widths 38, 100 and 200 at values 0 and 1) records the same ends on a slider wider than the thumb: the filled
track is empty at 0 and W wide at 1, and the thumb is at 0 and at W - 37.

Not probed: values between the ends on a narrow slider where the formula is negative (width 0) or on a slider without width (width 0);
settled by the filled track at 0.25 and 0.75 of widths 0 and 10. Not probed either: `opacity(_:)` on a container of a `List` or a
navigation container, whose own UIKit views the target does not fade.

## A slider in a list row

`Tests/ElementsOfRowsApp` (page 16) and `Tests/AccessibilityModifiersApp` (page 26) record rows of a default `List` that hold
a slider, alone or after a `Text` in an `HStack`: the row has the 52 points of a row of one line of text, not the 31 of
the slider and the row's 15 above and below, and the slider's 31 points lie about the row's middle. A plain list does
the same (`SwiftUI/FormParts/controls_list_window`). In a `Form` the slider stands 15 points below the top of its cell
(`controls_form_window`). On the target a slider in a list's row asks for 22 points, which is what those 52 leave, and
draws 31 about their middle; in a form's row it asks for 31. Not probed: a slider beside other content of its row in a
`VStack`, or in a row taller than 52 points; the target counts 22 in a list there too, so the slider reaches 4.5 points
past its place above and below.

### Thumb in the session picture

`SwiftUI/Tint/slider_parts_tinted` and the slider frame probes record the white thumb and its 37 by 24 point
frame. In a target session picture on white, the capsule was painted but blended into the row except where it
covered the track. The Slider and Toggle capsules cast a soft shadow in the session picture. The shadow is in a
layer beneath the capsule, outside the UIView tree.

The launch in `Tests/SliderThumbApp/recorded-trees.json` records a 37 by 24 point thumb.
In `Tests/SliderThumbApp/recorded-pixels.json`, the line through the middle at y = 200 has 109 consecutive
pure white pixels. The vertical line at x = 201 has 72 consecutive pure white pixels. On the white
background, the gray shadow is still visible 8 points above and about 10 points below that white run, with
its darkest gray at 241 above and 236 below, in 8-bit sRGB. The two off-center vertical lines sample
white again about 11 points below the capsule. The target uses one soft black shadow with 14% opacity,
a 12-point blur and a 1-point downward offset, following ADR-0301.

## Unspecified: remaining or additional cases

### All controls

- E1. Which UIKit classes stand below the hosting view for each control: the public one named above, or only private ones; how many views, and their frames.
- E2. Whether mounting, or a change of other state, calls the setter of the binding. One expects no call.
- E3. `body` counts of the owner, of a sibling and of a counted label after mounting, after a write to the bound state, after a write of an equal value, and after a change
  of unrelated state. The owner is expected once for each changed value that its `body` reads or passes on as `$value`.
- E4. A control driven by `Binding.constant`, by `Binding(get:set:)` over a reference, and by `@State`: equal frames and values.
- E5. The global frames before and after each change of value: equal, or not.
- E6. The state of the control when it leaves by a condition and returns: it shows the current value.

### Toggle

- T1. The frame with a fixed label narrower than the space: the whole offered width, or the sum of the parts. In a `VStack`, in an `HStack` beside a flexible and a fixed
  view, and in a frame of its own.
- T2. The size of the switch, and its vertical place beside a label lower than it and one higher: centered, or by a baseline for a text label.
- T3. The height of the toggle: the larger of label and switch, or with a minimum or padding of its own.
- T4. The least distance of label and switch, seen with a flexible label (a color without a frame): the label's width against the whole. What each gets in a space too
  narrow for both.
- T5. An unbounded proposal, by `sizeThatFits(in:)`: the ideal width.
- T6. A text label: the font of the environment inside, whether a long text wraps, and the place of a shorter one.
- T7. A label of two views: one above the other (D4), or side by side, with the distance; with two texts, whether the second gets another font. An empty label.
- T8. The distance to neighbors with default spacing in a `VStack` and an `HStack`: 8, or another.
- T9. `isOn` for both values at mounting, and after a change by the state in both directions.

### Slider

- S1. Height, and width at a small, a large and an unbounded proposal. In an `HStack` beside a flexible view: the share. A least width is possible.
- S2. Whether height and place follow a higher frame: centered in it, or filling it.
- S3. The distance to neighbors in both stacks with default spacing.
- S4. The value shown for a lower bound, an upper bound and a value between, with the ranges 0...1, 20...120 and -50...50: in the units of the range with its bounds, or
  scaled to 0 through 1 (D8 allows both). Read `value`, `minimumValue` and `maximumValue` together.
- S5. A value outside of the range, below and above: what is shown, and whether the binding is written.
- S6. The bound type `Float`, `Double` and `CGFloat`: equal results.
- S7. The range changes while the value stays: the value shown. A value that the new range no longer holds.
- S8. A step, with the value on a step and between two: the frame against that without a step, what is shown for the value between (as it is, or the nearest step), and
  whether mounting writes a rounded value. At most one probe, since the step itself is outside of the goal.

### Picker in the segmented style

- P1. Height, and width at a small, a large and an unbounded proposal: the whole width, or that of the content. Titles of equal and of different lengths, and two and five options.
- P2. Whether the label shows or takes space. Compare a short label, a long one and an empty string; the frames should agree if it does not.
- P3. The distance to neighbors in both stacks with default spacing.
- P4. The selected index for a selection equal to the first, a middle and the last tag, and after a change by the state.
- P5. A selection without an equal tag: index -1, or another; whether the binding is written. Tags of another type than the selection (`Int` against `String`). An
  optional selection of nil, and one with a value, with tags of the plain type; the same with `includeOptional: false`.
- P6. Options by `ForEach` without `tag`, with ids of the type of the selection; with a `tag` that differs from the id; options with a `tag` written outside of a `Group` of two.
  Two options with equal tags: which is selected (the first is a candidate).
- P7. The titles by `titleForSegment(at:)` for `Text` options, a literal and a string; a text with a font; whether a `GeometryReader` in the background of an option reports a
  frame at all. The evaluations of an option that is a view with its own `body`.
- P8. The number of options changes with the state, and the title of one changes: count, titles, index, and the frames after that.
- P9. The style on the picker itself and on a container of two pickers: equal. `.segmented` against `SegmentedPickerStyle()`.

### Divider

- V1. The thickness in a `VStack` and an `HStack`: one pixel of the display or a whole point; 1/3 and 1 are told apart by the frame at scale 3.
- V2. The length: the width offered to the `VStack`, or that of the widest sibling, with fixed siblings only, in a wider space. The same for the height in an `HStack`.
- V3. The distance to neighbors with default spacing in both stacks: 8, 0 or another, beside a color and beside a text.
- V4. Outside of a stack: alone in the hosting controller, in a frame, in a `ZStack`, and in a background: horizontal in each, or not. In a stack inside the other kind of stack, and inside a `Group` or
  a custom view in an `HStack`: the nearest stack decides, or not.
- V5. The ideal size with an unbounded proposal, in both axes.
- V6. `padding` on it, and a frame with a fixed height: which rectangle is measured.
- V7. The structural snapshot: whether it makes a UIKit view or none.

### Composition

- C1. A `VStack` with a toggle, a slider, a segmented picker, dividers and a circular progress view, in a frame of ordinary width with padding: all frames, and the values after the state changes each of the three.
- C2. The progress view with `CircularProgressViewStyle()` set on that whole stack: the frames of the other controls are unchanged.

## Segmented ideal width (P1)

The second oracle round records 64 and 160 points for two and five "A" titles (`picker_ideal_two_short`, `picker_ideal_five_short`). With all "Longer" titles the widths are 124 and 310 points (`picker_ideal_two_long`, `picker_ideal_five_long`), unchanged when only one title is "Longer" (`picker_ideal_two_mixed`, `picker_ideal_five_mixed`). The three-option `picker_ideal_size` records 186 points. These observations establish equal ideal segment widths governed by the widest title for these cases: 32 points per short segment, 62 per longer segment. Bounded proposals continue to use the offered width.

### The same widths under `SwiftUI/SystemFont`

The widths follow the advance of a title in the system font, which the target does not have (PROMPT.md §7.3 compares such probes in `SystemFont/` with a limit of the larger of 5% and
2 points). The five probes above that differ stay in this area with their goldens. Beside them the area `SwiftUI/SystemFont` gets probes of the same pickers: three options as
in `picker_ideal_size`, two with both titles long, two with one long, five with all long, five with one long.

- Only a record of kind `text` is compared with that limit. So each probe records the size of `sizeThatFits(in:)` with an unbounded proposal as a text measurement of one line, and
  nothing else that depends on a title. A `geometry` record of the same width would be compared to the pixel.
- The height of that size is not the control's: it is recorded as 127, the control's 31 and 96 more, which fit the safe area of the window. It is the same in the seven goldens here.
- They confirm the widths 186, 124 and 310. They do not settle the inset or the rounding, and passing there does not make the five probes here pass.

### Open points of the rule

The exact inset, minimum width for empty titles, and rounding of fractional title widths remain unspecified. The target measures title advances with its footnote font, adds a 20-point allowance, rounds each segment width up to a whole point, and enforces a 32-point minimum. This is a layout choice in the absence of a complete metric rule. The target's system font differs from the oracle's, so the longer-title widths remain a gap. The item closes probe coverage after the second review round.

## Not probed: changes by a touch

The target decides these by the documentation, and where it is silent by the last column. Unit tests assert the documented column only.

| Point | Documented | Choice where silent |
|---|---|---|
| A tap on the switch | the state changes (D5) | one write of the opposite value, when the finger is lifted |
| A tap on the label of a toggle | nothing said | nothing happens |
| A drag of the thumb | the bound value follows (D9) | "Dragging a slider", recorded |
| The beginning and the end of a drag | `onEditingChanged` once each (D10) | "Dragging a slider", recorded |
| A drag with a step | the positions are the increments (D12) | the nearest one; the upper bound is not exceeded |
| A touch on the track beside the thumb | nothing said | nothing happens |
| A tap on a segment | its tag is written (D20) | one write, when the finger is lifted |
| A tap on the selected segment | no change in UIKit | no write |
| A segment without a tag of the right type | nothing said | no write |
| The view after the write | updates as after any write ([ViewCore](ViewCore.md)) | |

What would settle them on the oracle is a real touch from outside of the process, by XCUITest: taps on the switch, on the label, on each segment and on the track, and a drag in three parts,
with the written values and the calls of `onEditingChanged` shown on screen.

## Dragging a slider

`Tests/DragDistancesApp/recorded-trees.json` drags a `Slider` and a `UISlider`, each 340 points wide, from the thumb's
middle and from 15 points beside it, by 20 to 140 points to both sides.

- Both behave alike. The drag begins at the first event 10 points or more along the slider from where the finger came down;
  the value then changes by the finger's way from that place divided by the slider's width (340, not the 303 the thumb's
  center travels), limited to the range. The place of the lift changes nothing ([UIScrollView](../UIKit/UIScrollView.md),
  D-drag4 and D-drag5).
- `onEditingChanged(true)` is logged after the drag has begun, not at touch down. A thumb touched without a drag is not
  recorded; the target then calls nothing.
- The two drags of 140 points settled 11.9 points of finger further than this rule, in both directions and both kinds.
  In `uislider-middle-140-left`, the log reads 0.432 at lift and the next step reads 0.397. Shorter drags did not show
  the same difference. The available steps all use the same speed, so whether speed accounts for the discrepancy
  remains open ([known gaps](../../known-gaps/SwiftUI/FormControls.md)).

## A button's row

A tap in a form row beside the short label of its `Button` runs the action (`DragDistancesApp`, step `tap-row`). The target
gives a `Button` of the automatic style that is itself a list's or form's row the part of the cell within the visible list
viewport. Navigation and bottom bars, search, keyboard coverage, and inset bars constrain that viewport for taps.
Rows also yield where a section header is drawn over them.
An uncovered device safe-area band remains tappable, including inside a navigation stack. The recording shows the
beside-label tap on a visible row. Partially visible rows, buttons inside a stack in a row, and buttons with an explicit
style were not recorded.

## Control sizes

`controlSize(_:)` replaces the system size of the controls within a view ([Buttons](Buttons.md), D11). The pages cited there give no metric for a
circular `ProgressView`, a `Toggle`, a `Slider` or a segmented `Picker` at any size. The goldens of the probes `control_size_*` record, at `mini`,
`small`, `regular`, `large` and `extraLarge`, in the light and the dark style:

- Spinner (`control_size_spinner`, `_spinner_neighbors`): 14 points square at `mini` and `small`, 20 at `regular`, 37 at `large` and `extraLarge`. It has
  eight directions of spoke at every size, in proportion to the side, and none at the center. The strongest spoke is the secondary label's color at about
  0.855 of its opacity, the spokes behind it fade by steps of 0.17 to about a third of that. The values turn with the time of the recording: the light ones
  stand half a step into the turn, as the one of `SystemFont/dark_picker_progress_points` does, the dark ones at a whole step.
- Toggle and slider (`control_size_toggle`, `_toggle_stacks`, `_slider`, `_slider_stacks`): the same frames, public views and samples at all five sizes.
- Segmented picker (`control_size_picker`, `_picker_stacks`): 31 points high up to `regular`, 48 at `large` and `extraLarge`; the control is a point higher, with
  corners of half its height, and the selected capsule 2 points inside its segment. Short titles keep the 32-point minimum width at every size. No probe
  separates the title's font by size.
- `control_size_group`, `_nested`: one size reaches every control below it and the innermost wins. `control_size_change`: each public view stays the same
  one when the size changes.

The target draws the spinner's spokes as rounded bars from about 0.2 to 0.47 of the side, a turn a second, with its own direction of turning: the
recordings show neither the outline of a spoke nor the motion. An untinted spinner's first frame stands half a step into the turn; a tinted one's at a
whole step, at which the shares of [Tint](Tint.md) are its strongest spoke's.

| Probe | What it records |
|---|---|
| `control_size_spinner` | the indicator alone: frame, image views, colors at its center and on three circles, sorted by brightness since it turns |
| `control_size_spinner_neighbors` | beside a text, and between colors and a text with default spacing |
| `control_size_spinner_red` | tinted red, and the circular style set under `small`: frames, image views and their tint, and whether the drawing is red |
| `control_size_spinner_indicator` | the `UIActivityIndicatorView`s below the host with style and color, and the view tree |
| `control_size_toggle`, `_slider`, `_picker` | frames, public views and sample points: on and off, values 0.25 and 1, two and three segments; a fixed width and the ideal size |
| `control_size_toggle_stacks`, `_slider_stacks`, `_picker_stacks` | the places of neighbors with default spacing |
| `control_size_picker_long_title` | the ideal size with one long title, which shows the title font |
| `control_size_group`, `_nested`, `_change` | one size around all controls and a bordered button, the inner of two sizes, a size that changes while shown |

`control_size_spinner_red` takes the place of `control_size_spinner_tint`, whose samples of the turning indicator did not agree in three
oracle runs.

Widths of texts in the system face are not recorded where the control's own measure can be told without them.

## Probe coverage

The compile probes exercise the new SwiftUI signatures and the documented UIKit
control members without constructing UIKit controls at runtime. Public layout
probes cover bounded and ideal sizes, stack spacing, labels, divider orientation,
and circular progress style scope. Public state probes record the available
UIKit values, frames, owner and sibling counts, model values, and setter logs.
A separate tree recording of the composed form follows the same state changes.
The holdout samples the public behaviors of bounded layout, stack spacing,
divider orientation, state writes, missing picker tags, and the composed progress
style with alternate ordinary inputs. The holdout source coverage is under
`conformance/holdout/`.

The final public area run reported 59 of 65 passing. The spacing and divider probes that previously required undeclared color members now compile with UIKit color initializers and pass. The concrete UIKit controls and their state-dependent child views pass `composition_live_tree`. `composition_tree` differs at the progress image's vertical position. The remaining structural snapshot and ideal-width differences are recorded individually in the gaps file.

The five added `SwiftUI/SystemFont` picker ideal-size probes pass under that area's tolerance. The oracle records `compiles: true` for `UIKit/UISegmentedControl/compile_members`. The standalone target run of that non-target area reports `no such module 'UIKit'`; `compile_uikit_controls` in this target area passes.

The ideal segmented picker recordings also compare two and five options with
uniform short titles, uniform longer titles, and a single longer title among
short ones. These show equal-width sizing controlled by the longest title for the recorded cases. They
use the system-rendered segment titles as in P1 and P7.

### Padded control group in a bottom-trailing overlay

The first-app launch recording (`docs/first-app-trees.md`) includes switches,
a segmented control and a slider in an overlay. Four public
`SwiftUI/SystemFont/control_overlay_*` probes mount the same three toggles,
segmented picker and slider in a Group with eight-point padding inside a
trailing-aligned VStack over a fixed 320-by-520 color. The overlay is aligned
bottom trailing. They compare opacity one and zero, with natural widths and
with maximum widths constrained by the largest toggle label width received
through a `PreferenceKey`. The state retains the greatest measured width so
that later layout passes with the width constraint cannot shrink it again.
Each case records the global control, label, stack and base frames, their
geometry-reader insets, the received and applied maximum widths, and the view
hierarchy. The two independent comparisons distinguish opacity effects on
control mounting or preferences from the layout changes induced by the
preference-driven frame. The oracle recorded the two preference-constrained
cases. Its natural-width cases ended in the recorder itself because an absent
applied maximum was encoded as an empty geometry record. Those two sources now
record absence as an empty value array and a present width as geometry. Their
new oracle recordings are now present. The natural-width cases have identical
frames at both opacities: the 320-by-258 stack ends at y=711 and its controls
have widths 304. Each toggle is 28 high with a 24-point separation to the next
toggle, including the two eight-point padding margins and the eight-point
stack spacing. The preference-constrained cases also agree across opacities.
Their applied maximum is 163.666667, the stack width is 179.666667, and the
three toggle frames have height 42.333333. The final measured label maximum
is 90 points. In the initial target run the natural first toggle began at
y=525 instead of y=461, a difference of four pairs of eight-point padding
margins. This establishes that the Group's frame and padding act on its
members, as described in ViewCore D5, instead of enclosing one aggregate
stack. The layout modifiers now distribute those operations over the members.
After this change and the initially-on switch correction, the natural-width
cases report only the three label widths and their measured maximum. The
preference-constrained
cases still differ in label measurements, applied widths and resulting vertical
geometry. The first-app scenario still reports differing title widths.

The app's panel measures the widths of the segmented control and the slider with
a minimum reducer that disregards widths of 40 points and less, and its
collapsed base is 44 by 44. With the stack's proposal kept across its axis
([Layout](Layout.md#recorded-by-the-first-apps-launch-tree)), the target gives
both controls the recorded x of 376 and width of 10, and the switches the
recorded x of 345.666667. The y coordinates on the target are 724, 760, 799,
838 and 874, against the recorded 727.666667, 760.333333, 798.666667,
837.333333 and 873.333333.

The launch tree has no label frames. The spacing between these rows is answered by probes, under "Rows that contain text". The panel
is fixed at `sizeCategory` `.medium`, whose footnote is 12 points (the table of
[UIFontTextStyles](../UIKit/UIFontTextStyles.md#content-size-categories)). With its distances, 4.561198 above and 7.531901 below a row, and with the
slider's row, which the app wraps in a `ZStack`, asking what its one `HStack` asks, the rows' offsets are 0, 32.561198, 71.093099, 109.625 and 145.625.
Rounded to pixels from the recorded first row these are the five recorded y coordinates, and the target's equal them.

### Switch accessibility fields

The first-app oracle tree records the off and on switch values and raw traits.
The public `toggle_accessibility_*` probes ask how the accessible fields
change when mounted switches are off, on, disabled in either state, have a
text label in the test font, or have an explicit custom accessibility label
assigned to the public UISwitch. They read the accessibility-element flag,
label, value, raw traits and accessibility frame directly and retain the
switch's root frame, value, enabled state and structural snapshot. The
oracle recordings report inactive elements with zero traits and frames, nil
labels and values except the explicitly assigned custom label, and false
`isEnabled` in both disabled cases. The hosted switch follows the inherited
SwiftUI `isEnabled` environment value. Its disabled tap behavior is exercised
by the target-only `testHostedFormControlBindingsByTouch` test (see
[SessionRequests](../NashiHost/SessionRequests.md)). Standalone element
activation remains open in [AccessibilityBasics](../../known-gaps/UIKit/AccessibilityBasics.md).

## Probes of the panel rows, container opacity and narrow controls

The answers are under "Rows that contain text" and "Faded containers and narrow controls". All controls are read through `UISwitch`, `UISlider` and `UISegmentedControl` found below the hosting view, ordered by their place in the window.

- Spacing of rows: `SwiftUI/SystemFont/panel_rows_default_spacing_wide` mounts, in a `VStack` with default spacing at width 360, a toggle with a footnote-bold text label, a text
  beside a segmented picker, a text beside a slider and two more such toggles, each padded 8 points at the sides. `panel_rows_default_spacing_overlay` mounts the same stack,
  360 wide, in the bottom-trailing overlay of a 44-point view. `default_spacing_pairs_footnote` and `default_spacing_pairs_title` record adjacent
  pairs: two toggles (text label, then color label), two text rows, a text row above a bare slider, a bare slider above a toggle, and a text row above a toggle. The title font
  makes a text line higher than the controls. All four record only the y and height of rows, labels and controls: widths follow the advances of the system face, which the
  target substitutes. No label is narrow enough to be truncated. The narrow widths of the panel are in the launch tree.
- Opacity: `SwiftUI/FormControls/opacity_zero_container_controls` and `opacity_nested_halves_controls` record the structural snapshot of a
  toggle, a segmented picker and a slider below a faded container, and each control's alpha and `superview?.alpha`.
- Narrow controls: `slider_narrower_than_thumb` (widths 0, 10, 18 and 30 at values 0, 0.5 and 1) and `picker_narrower_than_segments` (widths 6 and 10 with two and three options)
  record the snapshot and the frames, hidden flags and alphas of the `UIView` and `UIImageView` descendants relative to each control.
  `slider_wider_range_ends` records the same for sliders 38, 100 and 200 wide at values 0 and 1.
- Rows of only text: `SwiftUI/SystemFont/default_spacing_text_only_rows` records the y and height of rows of two texts beside each other, above and below
  a `Text`, and above a color, in footnote and title.
