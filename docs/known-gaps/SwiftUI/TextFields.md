<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/TextFields

What the area leaves out. The memo is [TextFields](../../spec/SwiftUI/TextFields.md).

## Behavior

- A field with a vertical axis takes no submit label and no keyboard traits; its `UITextView` is one only for text,
  focus and typing, and its insertion point stands at the end of the text. The border of its `roundedBorder`
  style is recorded only empty, and a tap in the margin around its text does not
  focus it. `SecureField` does not clear on editing again.
- A field under a bottom toolbar takes no tap anywhere in the toolbar's frame, beside its items too. What iOS does
  there is not recorded; an app recording that taps such a field could settle it.
- A button laid over a field gets no tap: the field takes it, in a navigation stack as outside one.
- A navigation stack in a sheet, or in a stack view below the top of the screen, draws its content once a safe area
  lower than it does after any later pass, so a field there moves up when it takes the focus. Which of the two iOS
  shows is not recorded; an app recording of a field in such a stack could settle it.
- A button that is a row of a `Form` takes a tap on its label only.
- The keyboard's return key reads "return" whatever `submitLabel` says.
- `onSubmit(of: .search)` runs for no field: the field of `searchable` traps where such an action reaches it
  ([Searchable](Searchable.md)).
- `accessibilityElement(children: .combine)` of a field traps.
- A field in a row of a `List` that is scrolled out of sight loses the focus.
- A label of a field without a prompt is read through `Text`, the stacks, groups and layout modifiers; another view
  around the text traps. A gradient foreground on a field traps.
- Under a session, a list row holding a field traps where a modifier writes.

## Editing descendants

- `editing_views_of_field_with_selection` records the two zero-size accessory views at field-relative
  y −2⅓ during typing, selection and collapse, and measures the selected stems at 18⅓ points
  high. The target anchors the accessories below the line at y 22 and uses the same 18⅔-point line
  height for the caret and stems. Recordings that vary text, keyboard assistance, and font size
  independently would distinguish when the accessory anchor moves and which metric the stems use.
- `editing_views_of_secure_field_through_done` and `editing_views_of_secure_field_in_list_row`
  record a 16-point empty caret and a 21-point typed caret at y 1. The typed caret starts at
  x 48½ after five characters and x 59 after six. The target uses an 18⅔-point line at y 0
  and positions the caret using the pixel-rounded secure-dot advance.
- `editing_views_of_secure_field_with_selection` records stems 20⅓ points high at y 1⅔ and
  a leading stem at x 10⅓ after one character. After six characters it records a 21-point
  caret at (59, 1). The target gives an 18⅔-point caret at (61, 0) using the secure-dot advance.
  For all three secure probes, recordings of empty and typed fields and both selection boundaries
  with multiple fonts and sizes, including the system font, could settle the caret and handle metrics.

## Differences from the app recording

The single-line editing descendants and their use of the app recordings are
described in [UIKit/FieldEditingViews](../UIKit/FieldEditingViews.md).

`tools/app-scenario --source-directory Tests/TextFieldsApp` passes the launch and differs afterwards only in these:

- After the second return key one reading has the unfocused secure field 20 high; the others, and the target, have
  20.333.

`tools/app-scenario --source-directory Tests/FieldsInNavigationApp` stops at its step `push`: the recorded link is an
element of a view of no public class, which the replay does not find. Its steps read by hand in a session, with a tap
on the link's row, give the recorded frames of the fields, the bar, the list and the frame readers. They differ in:

- iOS lays the form out in more passes at launch, so the recording logs frames of 0 and at 168 before the last ones.
- The inline titles are 42.7 and 40.7 wide, where iOS has 41.3 and 40.
- The return key after `Bo` leaves iOS's field with `no`: the keyboard corrects it. The target corrects nothing.

## Not declared

Nothing below is declared, so code that uses it does not build.

### Initializers

- The `LocalizedStringResource` initializers of both fields.
- `TextField` with a value: `value:format:` and `value:formatter:`, with and without `prompt`.
- `TextField` with a `selection` binding, and `TextSelection`.
- The deprecated ones with `onEditingChanged` or `onCommit`, of both fields.

### Modifiers and types

- `autocorrectionDisabled(_:)`, `disableAutocorrection(_:)`, `textContentType(_:)`, `submitScope(_:)`,
  `textSelection` and `textInputBorderShape(_:)`.
- `focusable`, `defaultFocus`, `focusedValue` and the rest of the focus system; `scrollDismissesKeyboard` belongs to
  `SwiftUI/ScrollPosition`.
- `Axis.Set`, and `Axis`'s `RawRepresentable` conformance, whose raw type the pages read do not give.
- `BorderedTextFieldStyle` and `textFieldStyle(.bordered)`, from iOS 27.0, after the oracle's 26.2.
  `SquareBorderTextFieldStyle`, which is for macOS.
- An app's own `TextFieldStyle`: the protocol's requirement is not public.

## Not observed by the probes

- Open, not verified against the oracle: a tap on a button beside a focused field in a bottom `safeAreaInset`, after typing has enabled it, and the button's accessibility label. `keyboard_inset_field_enables_button` records its frame, its enabled state and the hit test at its middle. A recording of an app under real touches would settle it.

The target declares none of these, so no probe uses them and the oracle records nothing about them:

- a field in a `Form` (U1; the styles are recorded in a stack and a `List`);
- a vertical field under `lineLimit` (U3);
- a focus state set from `task` (U10; `onAppear` and a set after mounting are recorded);
- `sendActions(for: .editingDidEndOnExit)` on the found field (U7; the delegate's return and a typed newline are
  recorded).

A tap and a typed newline are recorded in test apps; the software keyboard's own return key is not tapped by one.

## Accessibility modifiers on a field

In the Conversations oracle recording, the accessibility frame of the padded and decorated composer field covers its outer control, while the target reports the inner `UITextField` frame. This difference is present both before and during keyboard focus. The recording does not isolate which modifier attaches the outer frame to the element.

`accessibilityAddTraits`, `accessibilityRemoveTraits` and `accessibilityElement(children: .combine)` around a
`TextField` are unrecorded: a probe finds no element for a field without a client. An app recording under a session
that reads the element's traits, label and value could settle them.

## Field bodies (open, not verified against the oracle)

No compile probe references `TextField.body` or `SecureField.body`. A probe shaped like
`SwiftUI/WitnessInventory/compile_Slider_body`, reading `body` on `TextField<Text>` and `SecureField<Text>`, would
settle it. The probe set of this area is closed and at its bound of 70, so none was added.

## Editing views

`editing_views_by_font_size` records visible caret heights of 14, 22 and 34
points at custom font sizes 12, 19 and 31. The target rounds each half of
the padded line up to a whole point for the visible caret in rounded fields.
The target judge reports `editing_views_by_font_size` failing at size 31
after layout. The recording places the zero-size accessory at (91.5, 3⅔)
and the target places it at (84.5, 40), below the caret as at the smaller
sizes. Recordings at adjacent sizes and with the same caret position reached
with different text widths could distinguish the placement rules.

Step 3 of the start scenario records a 26-point system-font caret and a
zero-size accessory 23 points left of the target's prior position. The
public system-font recordings place the accessory at the caret's center
through direct delegate Return and resignation. They do not show the shift
in the scenario, which submits from the keyboard immediately after typing.

The public caret probes record the API rectangle separately from the
visible view. In `SwiftUI/SystemFont/editing_caret_rounded_neighbors` the
view heights are 26 and 27 points at system font sizes 19 and 21.
`SwiftUI/SystemFont/editing_caret_rounded_20` records 26 points at size 20.
`SwiftUI/SystemFont/editing_caret_borderless_20` records 25⅔ points in both
the API and the view. `editing_caret_rounded_custom_font` records an API
height of 20⅔ points and a view height of 22 at custom font size 19. The
custom-font caret probe passed in the 83/88 TextFields run. The three
SystemFont caret probes retain the horizontal advance differences in
[SystemFont](SystemFont.md).
For other rounded system font sizes, the target uses the padded line height
with the rounded field's minimum occupied height.

`Tests/CaretReturnApp/recorded-trees.json` confirms that software-keyboard
Done hides the caret and accessory without moving them after typing has
settled. The caret and accessory frames in field coordinates are
(44.5, 4, 2, 26) and (45.5, 33, 0, 0) in both the `type` and `done` steps.
The `done` step also records the submission label. The public editing probes call the delegate
directly. `submit_newline_text` records that `insertText("go\n")` leaves
the text `go ` and focus in the field without running `onSubmit`.

The `type-and-return` step confirms a separate caret and accessory update.
The simulator's submit callback and final tree both retain the final caret
at (44.5, 4, 2, 26), but keep both accessories at (23.5, 33, 0, 0), their
position in the earlier edit log at text `ma`. The target lays out the
caret and accessory together before submitting and places the accessory at
the final caret's horizontal center. The trace establishes the stale
accessory in this sequence. It does not establish which earlier layout the
accessory retains for a different burst of input. A comparison of bursts
with different character counts and explicit layout pauses could distinguish
the update rules.
