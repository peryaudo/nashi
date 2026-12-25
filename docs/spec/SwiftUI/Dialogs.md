<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Dialogs

Spec memo for `alert` and `confirmationDialog` on iPhone: a view asks the system to show a title, an optional message and a set of buttons (an alert also a text field) over the screen,
either while a Boolean binding is true or, with `presenting:`, while it is true and a value is there. The parts left out are in [the gaps file](../../known-gaps/SwiftUI/Dialogs.md).
Evaluation and identity are in [ViewCore](ViewCore.md) and [Updates](Updates.md), button roles in [Buttons](Buttons.md), a text field's binding in [TextFields](TextFields.md), and the other modal
presentations in [Sheet](Sheet.md) and [Covers](Covers.md).

The oracle answers are under "Oracle answers", what the target does is under "Target behavior", and what no probe holds is under "Not probed".

## Scope

What must match: the tree while an alert or dialog is open, the texts and buttons in it and their order, what a button does when it is activated, the writes to the binding, the text a field
writes, and closing. The look has only to be plausible ([ADR-0301](../../../DECISIONS.md)): the open alert or dialog has a soft shadow where iOS has one and no glass material, and single pixels
are bounded by PROMPT.md §7.6, "Single pixels in a line of an app". Each part drawn, texts included, is in the picture of a session at its place. At most 50 public probes, apart from those the
rule of PROMPT.md §7.4 (ADR-0355) adds.

## Sources

Fetched 2026-12-25, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/...`. S stands for `https://developer.apple.com/documentation/swiftui`, and H for
`https://developer.apple.com/design/human-interface-guidelines`. A tag such as [alert] stands for the page and its overloads (the overload URLs are in `api-docs/SwiftUI.json`).

| Tag | Page |
|---|---|
| [modal] | S/modal-presentations, S/view-presentation |
| [alert] | S/view/alert(_:ispresented:actions:) and S/view/alert(_:ispresented:actions:message:) |
| [alert-data] | S/view/alert(_:ispresented:presenting:actions:) and the form with `message:` |
| [dialog] | S/view/confirmationdialog(_:ispresented:titlevisibility:actions:) and the form with `message:` |
| [dialog-data] | S/view/confirmationdialog(_:ispresented:titlevisibility:presenting:actions:) and the form with `message:` |
| [error] | S/view/alert(ispresented:error:actions:) and the form with `message:` |
| [role] | S/buttonrole |
| [visibility] | S/visibility |
| [hig-alert] | H/alerts |
| [hig-sheet] | H/action-sheets |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2): they write `ContentBuilder` where the oracle's SDK has `ViewBuilder`. The declarations on the target keep `@ViewBuilder`.

## The forms

Both modifiers take the title as `LocalizedStringKey`, `Text`, a `StringProtocol` value or `LocalizedStringResource`, each with or without `message:`, and each with or without `presenting:`. That
is 16 forms of `alert` and 16 of `confirmationDialog` [alert] [alert-data] [dialog] [dialog-data]. The key, `Text` and string forms are listed from iOS 15.0, the resource forms from iOS 16.0.
`titleVisibility` is a `Visibility` (`automatic`, `visible`, `hidden`) with the default `automatic` [dialog] [visibility]. The builder closures are not `@escaping` in the declarations.

## Documented behavior

Presentation and closing:

- D1. The app presents nothing itself. SwiftUI watches the condition and presents when it changes; because it holds a binding, it can write it back on dismissal [modal].
- D2. An alert shows while `isPresented` is true. Activating any of its actions makes the system set the value to false and dismiss [alert].
- D3. All actions of an alert or dialog dismiss it after the action runs [alert] [dialog]. A cancel button does not have to dismiss anything in its own action [dialog].
- D4. With `presenting:`, the alert or dialog appears only when `isPresented` is true and the value is not `nil`. The actions and the message are built from the value. The value should not
  change while presented; later changes are ignored [alert-data] [dialog-data].

Buttons:

- D5. The system may reorder buttons by role and prominence [alert] [dialog]. The page gives no order.
- D6. The default button is more prominent; a `keyboardShortcut` of `defaultAction` chooses it [alert] [dialog].
- D7. An alert without actions gets a standard "OK" action. It gets no cancel action by default; a button with role `cancel` gives one [alert].
- D8. A confirmation dialog has a standard dismiss action by default, and a button with role `cancel` takes its place [dialog].
- D9. In a regular size class, iOS shows a confirmation dialog as a popover that is dismissed by a tap outside, without the standard dismiss action [dialog]. The oracle's iPhone in portrait
  has a compact width, so this is outside the scope.
- D10. A `destructive` role says that the button destroys data [role].
- D11. Only controls whose label is `Text` are supported; content of another kind is left out [alert] [dialog].
- D12. The message of an alert supports unstyled text only [alert].

Error form (declared as a trap, see the gaps file): the title comes from the error's `errorDescription` [error].

## Design guidance, not behavior

[hig-alert] and [hig-sheet] tell app authors what to do. They do not state what the framework does, so nothing here is taken as a rule without a golden. They say: an alert has a title,
optional informative text and up to three buttons, and on iOS can hold a text field, a secure one too; the likeliest button is on the trailing side of a row or at the top of a stack, a cancel
button on the leading side or at the bottom; on an action sheet destructive buttons are at the top and cancel at the bottom; a SwiftUI confirmation dialog includes a cancel button by default.

## What a probe can do

A probe sets the binding and the value from code and reads the tree. `accessibilityActivate()` on a label of an open alert or dialog, or on a view that holds it, returns `false` and runs nothing
(`activate_alert_buttons`, `activate_dialog_buttons`, `activate_again`), so what a tap does is held by the session test `Tests/NashiBuildTests/test_dialog_picture.py`.

## Oracle answers

Tree and presentation:

- An open alert or dialog is a second subtree of the window, on a controller that is presented: style `custom` for an alert, `popover` for a dialog; the controller's view is the plate
  (`presenter_while_open`, `alert_tree_snapshot`, `dialog_tree_snapshot`). An alert has a full-screen view of black at 0.2 behind it; a dialog does not dim the page (`drawn_dimming`).
- A binding that is true at mount shows the dialog at once (`initially_presented`). The presenter gets no `onAppear` or `onDisappear` call (`presenter_while_open`).
- When code writes `false` while it is open, the dialog closes and `false` is written to the binding twice (`code_driven_presentation`, `presenter_while_open`).
- `actions` and `message` run when the modifier is built, on every evaluation of the presenter's body, open or not (`closure_counts`). An open dialog keeps the texts and buttons it opened
  with (`content_updates_while_open`).
- While one is open, another alert that is asked for is not shown, and is not shown later when the first closes (`queued_alerts_same_view`, `alert_and_dialog_one_view`); of two asked at once
  the one attached first to the view shows.
- One exception: when code closes a confirmation dialog while an alert waits behind it, `false` is written twice to the dialog's binding and then twice to the alert's, and the alert shows all the
  same (`alert_and_dialog_one_view`, `queued_child_dialog_parent_alert`, `queued_parent_dialog_child_alert`). A waiting dialog never shows (`queued_two_dialogs`,
  `queued_child_alert_parent_alert`, `alert_and_dialog_one_view`).
- An alert taller than the screen stops 10 short of each end of the safe area and shows what starts inside it; a dialog the same (`frames_alert_sixteen_buttons`, `frames_dialog_sixteen_buttons`).
- An alert asked for on the presenter of an open sheet closes the sheet, writing its binding once, and then shows (`alert_with_sheet`).
- An alert on the content of a full-screen cover is presented over the cover, which stays. Closing it by code writes `false` twice to its binding and leaves the cover open
  (`alert_over_cover`).

Buttons and order:

- An alert with two buttons that fit has them side by side, the cancel one left, else in declaration order; three or more are stacked in declaration order with the cancel button last
  (`order_alert_pairs`, `order_alert_three`, `order_alert_many`, `frames_alert_long_buttons`). Destructive buttons are not moved.
- A dialog on the oracle's device stacks its buttons in declaration order and leaves cancel buttons out, and also disabled ones (`order_dialog`, `order_again`, `button_text_styles`).
- Of several cancel buttons only the last is kept (`two_cancel_alert`, `two_cancel_dialog`).
- An alert or dialog with no actions gets "OK". An alert with a destructive button and no cancel button gets "Cancel"; a dialog never gets one (`added_buttons_alert`, `added_buttons_dialog`,
  `added_buttons_again`, `empty_dialog_actions`).
- A button shows the first `Text` of its label, and is left out if there is none. In an alert a loose `Text` and a `Toggle`'s label show as buttons; in a dialog they are left out; pictures and
  colors are left out in both (`button_label_kinds`, `contents_in_alerts_again`, `contents_in_dialogs_again`, `views_that_are_not_buttons`).
- No button or title is bold except the title. All have the label color, a message the secondary label color (`button_text_styles`).

Titles and messages:

- A message is the first `Text` of its builder; an empty one gives no row. Without a title the message takes the title's place and size (`message_forms`, `message_and_title_forms_again`,
  `title_forms`). Styles of a title or message `Text` change no frame.
- A dialog shows its title only for `titleVisibility` `.visible`; the message shows in every case (`title_visibility`, `title_visibility_again`).
- A title key is not read as Markdown; a message, a button's title and a title resource are (`title_interpolation_and_markdown`, `message_and_title_forms_again`).

`presenting:`:

- With a `nil` value the alert opens all the same, with the title and "OK", and keeps that content when a value arrives (`presenting_nil_then_value`, `presenting_again`). The value of the opening
  stays until it closes (`presenting_value_changes`).

Text fields:

- Fields stand between the message and the buttons, 35 high and 13 apart, in declaration order, and the first takes the focus, with the plate centered above the keyboard. The binding is written
  with the field's text when it gains the focus, on every change and when it loses the focus (`field_layout`, `field_writes`, `field_again`). A dialog leaves fields out (`field_in_dialog`).

Modifiers on the parts of an alert:

- An accessibility label or value on a button, a field or the message shows in no view (`accessibility_label_on_parts`, `accessibility_value_on_parts`); a field states its text as its value.
- `focused` moves no focus and its state stays unset, while `onChange(of:)` on a field runs as the text changes, and code that writes the binding changes the field (`field_focus_flag`,
  `field_focus_among_two`).
- A field takes its keyboard type, return key and capitalization; its return key runs no `onSubmit`, inside or outside the alert, and leaves the alert open
  (`field_keyboard_traits_and_submit`).

## Target behavior

`Sources/SwiftUI/DialogContent.swift` reads the builders, `DialogView.swift` opens and closes, `DialogPresentation.swift` builds the views.

- Plate and places, from `frames_*`: an alert is 320 wide, centered in the safe area (above the keyboard with fields); texts are 30 in from its sides, buttons 48 high, 16 in and 8 apart. A dialog
  is 240 wide, wider for a long button title, at most the screen less 36.
- A dialog is a popover: above the view it is attached to when it fits there, else below, else beside it. The plate and its arrow stay 10 inside the safe area, so one above a view at the bottom
  edge moves up (`frames_dialog_anchor_edges`). With room on no side it starts 10 below the safe area's top and covers the view, centered on it, or moved to the leading or trailing side when
  more of it would show there; over a view that fills the screen it stands in the middle (`frames_dialog_anchor`, `frames_dialog_anchor_crowded`, `frames_dialog_long_texts`,
  `frames_dialog_sixteen_buttons`, `drawn_around_plate`). The rule for the side is inferred from these.
- A content taller than the plate scrolls in it with a finger.
- A sheet or cover that is asked to close while an alert or dialog is over it, by the dialog's button or by code, closes after the dialog has left.
- A tap on a button runs the action, then writes `false` to the binding and closes. A tap outside a dialog writes `false` and closes, and runs no action. A tap outside an alert does nothing.
- A button follows the `disabled` of the latest evaluation; titles and actions stay those of the opening.
- A dialog's labels get their accessibility entries when it opens, and its buttons are accessibility elements with the button trait.
- The plate is opaque with a soft shadow and no glass (ADR-0301).
- On a button, a field or a message, `disabled` and the environment apply. An accessibility label or value written there states nothing, and no view holds an identifier or hint.
  `focused` does nothing, `onChange(of:)` runs when a later evaluation has another value, and a field takes `keyboardType`, `submitLabel` and `textInputAutocapitalization`. A field states its
  text, or its prompt while empty, as its accessibility value, and shows what code writes to its binding. `onSubmit` never runs. `modifier(_:)` with a modifier of the app's, `onChange` with
  `initial: true` and the accessibility writes of traits, hiding and children trap under their names.

## Not probed

- A tap: the order of the action, the write and the removal, what `isPresented` reads inside the action, whether an action that presents again wins, and what a tap outside writes or runs (Q24, Q25, Q27).
  A probe cannot deliver one; the target writes `false` once, after the action.
- Whether `disabled` follows a text field's binding while the alert is open (Q23): no probe reads the button's enabled state.
- The exact width at which two alert buttons stack: "Send it tonight" stands side by side and "Download the file" does not (`two_button_widths_narrow`, `two_button_widths_wide`); the target stacks
  when a title is wider than its button less 24.
- The default button chosen by `keyboardShortcut(.defaultAction)` (Q12): not declared.
- Scrolling a tall dialog by touch, and whether an alert's title and message scroll with its buttons; in the target they do.
- A waiting alert when a tap closes the dialog; the target shows it, with no write.
- A sheet or cover closed from under its open alert: the order of the two closings, and whether the alert's binding is written. The target closes the alert first and writes nothing unless
  the sheet's content renders again.
- On the parts of an alert: accessibility traits, hiding and children, `modifier(_:)`, `onChange` with `initial: true`, and any of these modifiers in a confirmation dialog, which is taken to
  treat them as an alert does. What a secure field or an empty one states as its value; the target does as a page does.
